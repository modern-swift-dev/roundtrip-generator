import Foundation

/// Generates the edge-case contracts and compiles the output. See docs/edge-cases.md.
@main
struct EdgeCases {
    static func main() async {
        do {
            let failures = try await check(Selection(CommandLine.arguments.dropFirst()))
            exit(failures.isEmpty ? 0 : 1)
        } catch {
            print("\(error)")
            exit(1)
        }
    }

    private static func check(_ selection: Selection) async throws -> Failures {
        let repository = (0 ..< 4).reduce(URL(fileURLWithPath: #filePath)) { url, _ in url.deletingLastPathComponent() }
        let compiler = Compiler(repository: repository, output: repository.appendingPathComponent("build/edge-cases"))

        var count = 0
        var generated: [Target: [Check]] = [:]
        var failures: Failures = [:]
        await withTaskGroup(of: (Check, Outcome).self) { group in
            for (name, edgeCase) in EdgeCase.all where selection.contracts.contains(name) {
                for target in edgeCase.targets.union(edgeCase.refusals.keys) where selection.targets.contains(target) {
                    let check = Check(contract: name, target: target)
                    group.addTask { (check, edgeCase.outcome(check, output: compiler.output)) }
                }
            }
            for await (check, outcome) in group {
                count += 1
                switch outcome {
                    case .generated: generated[check.target, default: []].append(check)
                    case .refused: break
                    case let .failed(message): failures[check] = message
                }
            }
        }

        let toCompile = generated
        async let swift = compiler.compileSwift((toCompile[.swift] ?? []) + (toCompile[.vapor] ?? []))
        async let typescript = compiler.compileTypeScript(toCompile[.typescript] ?? [], sample: "typescript")
        async let express = compiler.compileTypeScript(toCompile[.express] ?? [], sample: "typescript-backend")
        async let openapi = compiler.lintOpenApi(toCompile[.openapi] ?? [])
        for found in try await [swift, typescript, express, openapi] {
            failures.merge(found) { first, _ in first }
        }

        let failed = failures.sorted { $0.key.description < $1.key.description }
        for (check, message) in failed {
            print("✗ \(check)\n\(message)\n")
        }
        print("\(count) checks, \(failed.count) failed\(failed.map { "\n✗ \($0.key)" }.joined())")
        print("The generated code is in \(compiler.output.path)")
        return failures
    }
}

/// The contracts and targets named on the command line. Naming none of a kind selects all of it.
struct Selection {
    var contracts = Set(EdgeCase.all.map(\.name))
    var targets = Set(Target.allCases)

    init(_ arguments: ArraySlice<String>) throws {
        let namedTargets = arguments.compactMap(Target.init)
        let namedContracts = arguments.filter { Target(rawValue: $0) == nil }
        if let unknown = namedContracts.first(where: { !contracts.contains($0) }) {
            throw HarnessError(description: """
            There is no contract or target named \(unknown).
            Contracts: \(contracts.sorted().joined(separator: ", "))
            Targets: \(Target.allCases.map(\.rawValue).joined(separator: ", "))
            """)
        }
        if !namedTargets.isEmpty {
            targets = Set(namedTargets)
        }
        if !namedContracts.isEmpty {
            contracts = Set(namedContracts)
        }
    }
}

/// What generating a contract for one target came to.
private enum Outcome {
    case generated
    /// The target refused the contract with the expected error.
    case refused
    case failed(String)
}

private extension EdgeCase {
    func outcome(_ check: Check, output: URL) -> Outcome {
        do {
            try write(generate(check), to: output.appendingPathComponent(check.path))
        } catch {
            let message = (error as? any LocalizedError)?.errorDescription ?? "\(error)"
            guard let expected = refusals[check.target] else {
                return .failed("Generation failed: \(message)")
            }
            return message.contains(expected) ? .refused : .failed("Expected the error: \(expected)\nbut it is: \(message)")
        }
        return refusals[check.target].map { .failed("Generation succeeded, but must fail with: \($0)") } ?? .generated
    }
}
