import Foundation
import GeneratorModels
import KotlinAndroidApiGenerator
import KotlinApiGenerator
import KotlinSpringBootGenerator
import OpenApiYamlGenerator
import SwiftApiGenerator
import SwiftVaporGenerator
import TypeScriptApiGenerator
import TypeScriptBackendGenerator

struct GeneratedFile {
    let path: String
    let contents: String
}

private struct DuplicateFileError: LocalizedError {
    let path: String

    var errorDescription: String? {
        "The contract and its supplier both generate \(path)"
    }
}

extension EdgeCase {
    func generate(_ check: Check) throws -> [GeneratedFile] {
        // Servers serve every API major; clients and OpenAPI documents are for one, here the newest.
        let clientPackage = package.majors.last.map { package.major($0) } ?? package
        return switch check.target {
            case .swift:
                try ApiPackageGenerator(package: clientPackage).generatedFiles().map { .init(path: $0.relativePath, contents: $0.contents) }
            case .vapor:
                // `Run` and the manifest are the same for every contract, and the Vapor sample compiles them.
                try SwiftVaporApiPackageGenerator(
                    package: package,
                    options: .init(moduleName: check.moduleName, generatePackage: false, generateRunTarget: false),
                ).generatedFiles().map { .init(path: $0.relativePath, contents: $0.contents) }
            case .typescript:
                try TypeScriptApiPackageGenerator(
                    package: clientPackage,
                    options: typeScriptMappings.reduce(.standaloneProject(flavor: .tanStackQuery)) { $0.mapping($1) },
                )
                .generatedFiles().map { .init(path: $0.relativePath, contents: $0.contents) }
            case .express:
                try TypeScriptBackendApiPackageGenerator(package: package).generatedFiles().map { .init(path: $0.relativePath, contents: $0.contents) }
            case .openapi:
                try OpenApiYamlPackageGenerator(package: clientPackage).generatedFiles().map { .init(path: $0.relativePath, contents: $0.contents) }
            case .kotlin:
                try kotlinClient(clientPackage) { package, basePackage, runtimePackage, features in
                    try KotlinApiPackageGenerator(package: package, options: .init(
                        basePackage: basePackage,
                        generateRuntime: runtimePackage == nil,
                        runtimePackage: runtimePackage,
                        generateKoinModule: features.contains(.koinModule),
                        generateMocks: features.contains(.mocks),
                        layout: .existingProject,
                    )).generatedFiles().map { .init(path: $0.relativePath, contents: $0.contents) }
                }
            case .android:
                try kotlinClient(clientPackage) { package, basePackage, runtimePackage, features in
                    try KotlinAndroidApiPackageGenerator(package: package, options: .init(
                        basePackage: basePackage,
                        generateRuntime: runtimePackage == nil,
                        runtimePackage: runtimePackage,
                        generateKoinModule: features.contains(.koinModule),
                        generateMocks: features.contains(.mocks),
                        layout: .existingProject,
                    )).generatedFiles().map { .init(path: $0.relativePath, contents: $0.contents) }
                }
            case .spring:
                try withSupplier(package) { package, isSupplier in
                    try KotlinSpringBootApiPackageGenerator(package: package, options: .init(
                        basePackage: kotlinBasePackage,
                        generateRuntime: !isSupplier,
                        layout: .existingProject,
                    )).generatedFiles().map { .init(path: $0.relativePath, contents: $0.contents) }
                }
        }
    }

    /// Generates the contract and the package that supplies some of its types, which must not write the same file.
    private func withSupplier(_ package: ApiPackage, generate: (_ package: ApiPackage, _ isSupplier: Bool) throws -> [GeneratedFile]) throws -> [GeneratedFile] {
        let files = try generate(package, false)
        guard let supplier else {
            return files
        }
        let supplied = try generate(supplier, true)
        if let path = Set(files.map(\.path)).intersection(supplied.map(\.path)).min() {
            throw DuplicateFileError(path: path)
        }
        return files + supplied
    }

    /// Generates one client, and with ``KotlinFeature/sharedRuntime`` also an empty one whose runtime it uses.
    private func kotlinClient(
        _ package: ApiPackage,
        generate: (_ package: ApiPackage, _ basePackage: String, _ runtimePackage: String?, _ features: Set<KotlinFeature>) throws -> [GeneratedFile],
    ) throws -> [GeneratedFile] {
        guard kotlinFeatures.contains(.sharedRuntime) else {
            return try withSupplier(package) { package, isSupplier in
                try generate(package, kotlinBasePackage, isSupplier ? kotlinBasePackage : nil, isSupplier ? [] : kotlinFeatures)
            }
        }
        let empty = ApiPackage(name: "Shared", targetDirUrl: .unused, modules: [])
        return try generate(package, kotlinBasePackage, "com.example.shared", kotlinFeatures) + generate(empty, "com.example.shared", nil, [])
    }
}

/// Makes `directory` hold exactly these files, and returns whether that changed anything.
///
/// Unchanged files are not touched, so the next build can skip them.
func write(_ files: [GeneratedFile], to directory: URL) throws -> Bool {
    let fileManager = FileManager.default
    var changed = false
    try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
    let paths = Set(files.map(\.path))
    for path in try fileManager.subpathsOfDirectory(atPath: directory.path) where !paths.contains(path) {
        let url = directory.appendingPathComponent(path)
        if try url.resourceValues(forKeys: [.isRegularFileKey]).isRegularFile == true {
            try fileManager.removeItem(at: url)
            changed = true
        }
    }
    for file in files {
        let url = directory.appendingPathComponent(file.path)
        if (try? String(contentsOf: url, encoding: .utf8)) != file.contents {
            try fileManager.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            try file.contents.write(to: url, atomically: true, encoding: .utf8)
            changed = true
        }
    }
    return changed
}
