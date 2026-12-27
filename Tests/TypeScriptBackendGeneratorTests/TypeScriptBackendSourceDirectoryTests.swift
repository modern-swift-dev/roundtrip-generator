import Foundation
import GeneratorModels
import Testing
@testable import TypeScriptBackendGenerator

struct TypeScriptBackendSourceDirectoryTests {
    private let root = FileManager.default.temporaryDirectory.resolvingSymlinksInPath().appendingPathComponent(UUID().uuidString)

    @Test(arguments: ["src/generated", "src/client", "src/api/v1", "lib/client", "generated"])
    func `every relative import of a standalone project names a generated file`(directory: String) throws {
        let files = try generatedFiles(directory)
        let paths = Set(files.map(\.relativePath))
        for file in files where file.relativePath.hasSuffix(".ts") {
            for match in file.contents.matches(of: /from "(\.[^"]+)\.js"/) {
                let folder = root.appendingPathComponent(file.relativePath).deletingLastPathComponent()
                let imported = folder.appendingPathComponent(match.1 + ".ts").standardizedFileURL.path.dropFirst(root.path.count + 1)
                #expect(paths.contains(String(imported)), "\(file.relativePath) imports \(match.1)")
            }
        }
    }

    @Test(.enabled(if: ProcessInfo.processInfo.environment["ROUNDTRIP_BACKEND_RUNTIME_TEST"] != nil), arguments: ["src/client", "lib/client"])
    func `a standalone project compiles and its package entry loads`(directory: String) throws {
        defer { try? FileManager.default.removeItem(at: root) }
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        for file in try generatedFiles(directory) {
            try file.write(to: root)
        }
        // Resolving the folder follows `main` in package.json, so this fails when it does not name a compiled file.
        try """
        import { createRequire } from "node:module";
        const { createApp } = await import(createRequire(import.meta.url).resolve("./"));
        createApp({ admin: { users: { get: () => ({ body: { name: "Ada" } }) } } });
        """.write(to: root.appendingPathComponent("test.mjs"), atomically: true, encoding: .utf8)
        try run("npm", "install", "--ignore-scripts", "--package-lock=false")
        try run("npm", "run", "build")
        try run("node", "test.mjs")
    }

    @Test(arguments: ["src", "Src", "src/app.ts", "package.json", "src/index.ts/client", "src//client", "../client"])
    func `a directory that clashes with the project's own files is refused`(directory: String) {
        #expect(throws: TypeScriptBackendGeneratorError.invalidSourceDirectory(directory)) {
            try generatedFiles(directory)
        }
    }

    private func generatedFiles(_ directory: String) throws -> [TypeScriptBackendGeneratedTextFile] {
        let user = ApiTypeSchema.object("User") { .string("name") }
        let package = ApiPackage(name: "Example", targetDirUrl: root) {
            ApiModule(name: "Admin") {
                ApiService(name: "Users", references: [user]) {
                    .get(name: "get", path: .relative("/user"), response: user.asRef)
                }
            }
        }
        return try TypeScriptBackendApiPackageGenerator(
            package: package,
            options: .standaloneProject(packageName: "example", sourceDirectory: directory),
        ).generatedFiles()
    }

    private func run(_ arguments: String...) throws {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/env")
        process.arguments = arguments
        process.currentDirectoryURL = root
        let output = Pipe()
        process.standardOutput = output
        process.standardError = output
        try process.run()
        let text = String(data: output.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? ""
        process.waitUntilExit()
        #expect(process.terminationStatus == 0, "\(text)")
    }
}
