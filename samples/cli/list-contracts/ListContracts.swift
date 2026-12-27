import Foundation
import PackagePlugin

/// Writes `EdgeCase.all` from the file names in `Contracts`, so adding a contract only adds a file.
@main
struct ListContracts: BuildToolPlugin {
    func createBuildCommands(context: PluginContext, target: any Target) throws -> [Command] {
        guard let sources = target.sourceModule?.sourceFiles else {
            return []
        }
        let names = sources.map(\.url)
            .filter { $0.deletingLastPathComponent().lastPathComponent == "Contracts" }
            .map { $0.deletingPathExtension().lastPathComponent }
            .sorted()
        let list = """
        extension EdgeCase {
            static let all: [(name: String, edgeCase: EdgeCase)] = [
        \(names.map { "        (\"\($0)\", .\($0))" }.joined(separator: ",\n"))
            ]
        }

        """
        let output = context.pluginWorkDirectoryURL.appendingPathComponent("AllContracts.swift")
        return [.buildCommand(
            displayName: "List edge-case contracts",
            executable: URL(fileURLWithPath: "/bin/sh"),
            arguments: ["-c", #"printf '%s' "$1" > "$2""#, "sh", list, output.path],
            outputFiles: [output],
        )]
    }
}
