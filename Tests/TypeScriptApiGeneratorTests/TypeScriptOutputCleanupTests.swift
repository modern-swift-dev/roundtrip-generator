import Foundation
import GeneratorModels
import Testing
@testable import TypeScriptApiGenerator

struct TypeScriptOutputCleanupTests {
    @Test func `aliased output preserves current files and removes stale files`() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let actual = root.appendingPathComponent("actual")
        let alias = root.appendingPathComponent("alias")
        try FileManager.default.createDirectory(at: actual, withIntermediateDirectories: true)
        try FileManager.default.createSymbolicLink(at: alias, withDestinationURL: actual)
        let package = ApiPackage(name: "Example", targetDirUrl: alias, modules: [], referencedModules: [], references: [], commonReferences: [], imports: [])
        let generator = TypeScriptApiPackageGenerator(package: package)
        let files = try generator.generatedFiles()
        let source = try #require(files.first { $0.relativePath.hasSuffix(".ts") })
        let stale = alias.appendingPathComponent(source.relativePath).deletingLastPathComponent().appendingPathComponent("Obsolete.ts")
        try FileManager.default.createDirectory(at: stale.deletingLastPathComponent(), withIntermediateDirectories: true)
        try (TypeScriptGeneratedTextFile.managedHeader + "\n").write(to: stale, atomically: true, encoding: .utf8)
        try generator.write()
        for file in files {
            #expect(FileManager.default.fileExists(atPath: alias.appendingPathComponent(file.relativePath).path))
        }
        #expect(!FileManager.default.fileExists(atPath: stale.path))
    }

    @Test func `regeneration keeps hand-written files and another client's files nested in the source directory`() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let package = ApiPackage(name: "Example", targetDirUrl: root, modules: [], referencedModules: [], references: [], commonReferences: [], imports: [])
        let kept = [
            "src/generated/handwritten.ts": "export const handwritten = true;\n",
            "src/handwritten.ts": "export const alsoHandwritten = true;\n",
            "src/generated/v1/models.ts": TypeScriptGeneratedTextFile.managedHeader + "\n"
        ]
        for (path, contents) in kept {
            let url = root.appendingPathComponent(path)
            try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            try contents.write(to: url, atomically: true, encoding: .utf8)
        }

        try TypeScriptApiPackageGenerator(package: package).write()

        for path in kept.keys {
            #expect(FileManager.default.fileExists(atPath: root.appendingPathComponent(path).path), "\(path) was deleted")
        }
    }
}
