import Foundation
import GeneratorModels
@testable import TypeScriptApiGenerator

/// Generates a client for `package`, compiles it, and runs `script` as a Node module next to it.
/// `sources` are extra files to compile, by path.
func runTypeScriptClient(
    of package: ApiPackage,
    options: TypeScriptGeneratorOptions = .init(),
    sources: [String: String] = [:],
    script: String,
) throws {
    let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: root) }
    try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
    for file in try TypeScriptApiPackageGenerator(package: package, options: options).generatedFiles() {
        try file.write(to: root)
    }
    for (path, source) in sources {
        try source.write(to: root.appendingPathComponent(path), atomically: true, encoding: .utf8)
    }
    try script.write(to: root.appendingPathComponent("test.mjs"), atomically: true, encoding: .utf8)
    try runNpm(["install", "--ignore-scripts", "--package-lock=false"], in: root)
    try runNpm(["run", "build"], in: root)
    try runNpm(["exec", "--", "node", "test.mjs"], in: root)
}

private func runNpm(_ arguments: [String], in directory: URL) throws {
    let process = Process()
    process.executableURL = URL(fileURLWithPath: "/usr/bin/env")
    process.arguments = ["npm"] + arguments
    process.currentDirectoryURL = directory
    let output = Pipe()
    process.standardOutput = output
    process.standardError = output
    try process.run()
    let message = String(data: output.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? ""
    process.waitUntilExit()
    guard process.terminationStatus == 0 else {
        throw NSError(domain: "TypeScriptApiGeneratorTests", code: Int(process.terminationStatus), userInfo: [NSLocalizedDescriptionKey: message])
    }
}
