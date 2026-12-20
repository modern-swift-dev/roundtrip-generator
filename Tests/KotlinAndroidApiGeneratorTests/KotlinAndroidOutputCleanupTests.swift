import Foundation
import GeneratorModels
@testable import KotlinAndroidApiGenerator
import Testing

struct KotlinAndroidOutputCleanupTests {
    @Test func `aliased output preserves current files and removes stale files`() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let actual = root.appendingPathComponent("actual")
        let alias = root.appendingPathComponent("alias")
        try FileManager.default.createDirectory(at: actual, withIntermediateDirectories: true)
        try FileManager.default.createSymbolicLink(at: alias, withDestinationURL: actual)
        let package = ApiPackage(name: "Example", targetDirUrl: alias, modules: [], referencedModules: [], references: [], commonReferences: [], imports: [])
        let generator = KotlinAndroidApiPackageGenerator(package: package)
        let files = try generator.generatedFiles()
        let source = try #require(files.first { $0.relativePath.hasSuffix(".kt") })
        let stale = alias.appendingPathComponent(source.relativePath).deletingLastPathComponent().appendingPathComponent("Obsolete.kt")
        try FileManager.default.createDirectory(at: stale.deletingLastPathComponent(), withIntermediateDirectories: true)
        try (KotlinAndroidGeneratedTextFile.managedHeader + "\n").write(to: stale, atomically: true, encoding: .utf8)
        try generator.write()
        for file in files {
            #expect(FileManager.default.fileExists(atPath: alias.appendingPathComponent(file.relativePath).path))
        }
        #expect(!FileManager.default.fileExists(atPath: stale.path))
    }

    @Test func `clients of two majors in one source root keep each other's files`() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let operation = ApiOperation.get(name: "list", path: .relative("/items"), security: .unsecured).versioned(.v1, .v2)
        let package = ApiPackage(name: "Example", targetDirUrl: root, modules: [
            ApiModule(name: "Catalog", definitions: [ApiService(name: "Items", operations: [operation])])
        ])
        let v2 = KotlinAndroidApiPackageGenerator(package: package.major(.v2), options: .existingProject(basePackage: "com.example.api"))
        let v1 = KotlinAndroidApiPackageGenerator(package: package.major(.v1), options: .existingProject(basePackage: "com.example.apiv1"))

        try v2.write()
        try v1.write()
        try v2.write()

        for file in try v1.generatedFiles() + v2.generatedFiles() {
            #expect(FileManager.default.fileExists(atPath: root.appendingPathComponent(file.relativePath).path))
        }
    }
}
