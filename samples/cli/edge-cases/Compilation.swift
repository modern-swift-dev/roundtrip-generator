import Foundation

/// The outputs of the checks that failed.
typealias Failures = [Check: String]

struct HarnessError: Error, CustomStringConvertible {
    let description: String
}

/// The strict compiler options of `samples/tsconfig.strict.json`.
private struct StrictOptions: Decodable {
    let compilerOptions: [String: Bool]
}

/// Compiles generated code with dependencies shared by all contracts.
struct Compiler {
    let repository: URL
    /// The directory of the generated code, with one directory per target.
    let output: URL
    /// How many processes run at the same time.
    let jobs = min(ProcessInfo.processInfo.activeProcessorCount, 6)

    /// The files that decide how generated code is compiled, and with which dependencies.
    var inputs: [URL] {
        [
            "samples/swift-client-tests/Package.resolved",
            "samples/typescript/package-lock.json",
            "samples/typescript-backend/package-lock.json",
            "samples/tsconfig.strict.json",
            "samples/kotlin/gradle/libs.versions.toml",
            "samples/android/gradle/libs.versions.toml",
            "samples/spring/gradle/libs.versions.toml",
            "samples/cli/edge-cases/gradle/build.gradle.kts",
            "samples/cli/edge-cases/Compilation.swift"
        ].map(repository.appendingPathComponent)
    }

    /// Compiles the Swift clients and Vapor servers in one package, with one module per contract and target.
    ///
    /// A build stops at the first module that fails. That module is then left out and the rest is built again, so that every
    /// failure is found and every other module is known to compile.
    func compileSwift(_ checks: [Check]) async throws -> Failures {
        guard !checks.isEmpty else {
            return [:]
        }
        var failures: Failures = [:]
        // Sorted, so that the manifest only changes when the checks do.
        var remaining = checks.sorted { $0.path < $1.path }
        // Pin the dependencies to the versions the samples are tested with.
        try write(
            String(contentsOf: repository.appendingPathComponent("samples/swift-client-tests/Package.resolved"), encoding: .utf8),
            to: "Package.resolved",
        )
        while !remaining.isEmpty {
            try write(swiftManifest(remaining), to: "Package.swift")
            let build = try await run("swift", "build", "-j", "\(jobs)", "--disable-index-store", in: output)
            if build.succeeded {
                break
            }
            let found = try attribute(build, to: remaining) { $0.contains(": error: ") }
            failures.merge(found) { first, _ in first }
            remaining.removeAll { found[$0] != nil }
        }
        return failures
    }

    /// Compiles the Kotlin code in one Gradle build, with one project per contract and target.
    func compileKotlin(_ checks: [Check]) async throws -> Failures {
        guard !checks.isEmpty else {
            return [:]
        }
        // Compiled code is not compiled again, so keeping the output would only take space.
        defer { try? FileManager.default.removeItem(at: output.appendingPathComponent(".gradle-build")) }
        let build = try await run(
            repository.appendingPathComponent("samples/kotlin/gradlew").path,
            "-p", repository.appendingPathComponent("samples/cli/edge-cases/gradle").path,
            "--project-cache-dir", output.appendingPathComponent(".gradle").path,
            "-Pkotlin.project.persistent.dir=\(output.appendingPathComponent(".kotlin").path)",
            "-Pchecks=\(checks.map(\.path).sorted().joined(separator: ","))",
            "--max-workers", "\(jobs)", "--console", "plain", "--continue", "compileContract",
            in: output,
        )
        return build.succeeded ? [:] : try attribute(build, to: checks) { $0.hasPrefix("e: ") }
    }

    /// The compiler errors of a failed build, by the check whose generated file they name.
    private func attribute(_ build: CommandResult, to checks: [Check], isError: (Substring) -> Bool) throws -> Failures {
        let errors = Set(build.output.split(separator: "\n").filter(isError)).sorted()
        var failures: Failures = [:]
        for check in checks {
            let own = errors.filter { $0.contains("/\(check.path)/") }
            failures[check] = own.isEmpty ? nil : own.joined(separator: "\n")
        }
        guard !failures.isEmpty else {
            throw HarnessError(description: "A build failed outside the contracts:\n\(build.output)")
        }
        return failures
    }

    private func swiftManifest(_ checks: [Check]) -> String {
        let targets = checks.map { check in
            let path = check.target == .vapor ? "\(check.path)/Sources/\(check.moduleName)" : check.path
            let dependencies = check.target == .vapor ? "vapor" : "client"
            return "        .target(name: \"\(check.moduleName)\", dependencies: \(dependencies), path: \"\(path)\")"
        }
        return """
        // swift-tools-version: 6.4
        import PackageDescription

        let client: [Target.Dependency] = [
            .product(name: "RoundTrip", package: "roundtrip-swift"),
            .product(name: "RoundTripREST", package: "roundtrip-swift")
        ]
        let vapor: [Target.Dependency] = [.product(name: "Vapor", package: "vapor")]

        let package = Package(
            name: "EdgeCases",
            platforms: [.macOS(.v15)],
            dependencies: [
                .package(url: "https://github.com/modern-swift-dev/roundtrip-swift.git", from: "4.0.0"),
                .package(url: "https://github.com/vapor/vapor.git", from: "4.122.4")
            ],
            targets: [
        \(targets.joined(separator: ",\n"))
            ],
            swiftLanguageModes: [.v6]
        )

        """
    }

    /// Compiles each generated TypeScript project with the npm packages of the sample for the same target, and with the
    /// strict options that an application may use.
    func compileTypeScript(_ checks: [Check], sample: String) async throws -> Failures {
        guard let target = checks.first?.target else {
            return [:]
        }
        let sample = repository.appendingPathComponent("samples/\(sample)")
        let modules = sample.appendingPathComponent("node_modules")
        if try modificationDate(modules.appendingPathComponent(".package-lock.json")) < modificationDate(sample.appendingPathComponent("package-lock.json")) {
            let install = try await run("npm", "ci", "--ignore-scripts", in: sample)
            guard install.succeeded else {
                throw HarnessError(description: "npm ci failed in \(sample.path):\n\(install.output)")
            }
        }
        // The projects find their packages in the closest `node_modules` above them.
        let link = output.appendingPathComponent("\(target)/node_modules")
        try? FileManager.default.removeItem(at: link)
        try FileManager.default.createSymbolicLink(at: link, withDestinationURL: modules)
        let strict = try JSONDecoder().decode(StrictOptions.self, from: Data(contentsOf: repository.appendingPathComponent("samples/tsconfig.strict.json")))
        let options = strict.compilerOptions.sorted { $0.key < $1.key }.flatMap { ["--\($0.key)", "\($0.value)"] }
        return try await runEach(checks) { [link.appendingPathComponent(".bin/tsc").path, "-p", $0.path] + options }
    }

    func lintOpenApi(_ checks: [Check]) async throws -> Failures {
        guard !checks.isEmpty else {
            return [:]
        }
        let redocly = ["npx", "--yes", "@redocly/cli@2.87.0"]
        // Download it once, before the parallel runs.
        let download = try await run(redocly + ["--version"], in: output)
        guard download.succeeded else {
            throw HarnessError(description: "redocly is not available:\n\(download.output)")
        }
        return try await runEach(checks) { redocly + ["lint", "--extends", "spec", "\($0.path)/openapi.yaml"] }
    }

    /// Runs one command per check, some at the same time. A check fails when its command does.
    private func runEach(_ checks: [Check], command: (Check) -> [String]) async throws -> Failures {
        try await withThrowingTaskGroup(of: (Check, CommandResult).self) { group in
            var failures: Failures = [:]
            func collect(_ finished: (Check, CommandResult)?) {
                if let (check, result) = finished, !result.succeeded {
                    failures[check] = result.output
                }
            }
            for (index, check) in checks.enumerated() {
                if index >= jobs {
                    try await collect(group.next())
                }
                let arguments = command(check)
                group.addTask { try await (check, run(arguments, in: output)) }
            }
            while let finished = try await group.next() {
                collect(finished)
            }
            return failures
        }
    }

    private func write(_ contents: String, to path: String) throws {
        let url = output.appendingPathComponent(path)
        if (try? String(contentsOf: url, encoding: .utf8)) != contents {
            try contents.write(to: url, atomically: true, encoding: .utf8)
        }
    }

    /// When the file was last changed, or the distant past when it does not exist.
    private func modificationDate(_ url: URL) throws -> Date {
        guard FileManager.default.fileExists(atPath: url.path) else {
            return .distantPast
        }
        return try url.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate ?? .distantPast
    }
}

struct CommandResult {
    let succeeded: Bool
    let output: String
}

private func run(_ arguments: String..., in directory: URL) async throws -> CommandResult {
    try await run(arguments, in: directory)
}

private func run(_ arguments: [String], in directory: URL) async throws -> CommandResult {
    try await withCheckedThrowingContinuation { continuation in
        DispatchQueue.global().async {
            continuation.resume(with: Result {
                let process = Process()
                process.executableURL = URL(fileURLWithPath: "/usr/bin/env")
                process.arguments = arguments
                process.currentDirectoryURL = directory
                let pipe = Pipe()
                process.standardOutput = pipe
                process.standardError = pipe
                try process.run()
                let output = pipe.fileHandleForReading.readDataToEndOfFile()
                process.waitUntilExit()
                // SwiftPM asks the compiler for colors even when it does not write to a terminal.
                let text = (String(bytes: output, encoding: .utf8) ?? "The output is not UTF-8.").replacing(/\u{1B}\[[0-9;]*m/, with: "")
                return CommandResult(succeeded: process.terminationStatus == 0, output: text)
            })
        }
    }
}
