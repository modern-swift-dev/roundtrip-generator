import Foundation
import GeneratorModels
import SwiftApiGenerator
import Testing

struct SwiftGenerationPreviewTests {
    private func generator(at url: URL) -> ApiPackageGenerator {
        ApiPackageGenerator(package: ApiPackage(
            name: "Example", targetDirUrl: url, modules: [], referencedModules: [],
            references: [.object(typeName: "User", properties: [.string("name")])],
            commonReferences: [], imports: [],
        ))
    }

    @Test func `preview does not create destination and matches write`() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let destination = root.appendingPathComponent("Generated")
        let generator = generator(at: destination)
        let files = try generator.generatedFiles()
        #expect(!files.isEmpty)
        #expect(!FileManager.default.fileExists(atPath: root.path))
        try generator.write()
        for file in files {
            #expect(try String(contentsOf: destination.appendingPathComponent(file.relativePath), encoding: .utf8) == file.contents)
            for module in ["Foundation", "RoundTrip", "RoundTripREST"] {
                #expect(file.contents.contains("import \(module)"))
            }
        }
    }

    @Test func `writing over existing output replaces the directory and leaves no temporary siblings`() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let destination = root.appendingPathComponent("Generated")
        let generator = generator(at: destination)
        try generator.write()
        let stale = destination.appendingPathComponent("Stale.swift")
        try "// stale".write(to: stale, atomically: true, encoding: .utf8)
        try generator.write()
        #expect(!FileManager.default.fileExists(atPath: stale.path))
        for file in try generator.generatedFiles() {
            #expect(try String(contentsOf: destination.appendingPathComponent(file.relativePath), encoding: .utf8) == file.contents)
        }
        #expect(try FileManager.default.contentsOfDirectory(atPath: root.path) == ["Generated"])
    }

    @Test func `managed write preserves handwritten files and removes stale sources`() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let generator = generator(at: root)
        try generator.write()
        let handwritten = root.appendingPathComponent("Notes.swift")
        try "// handwritten".write(to: handwritten, atomically: true, encoding: .utf8)
        let stale = root.appendingPathComponent("Old.generated.swift")
        try "// ☠️☠️☠️ This is generated code, modify at your own risk".write(to: stale, atomically: true, encoding: .utf8)
        try generator.write(outputPolicy: .replaceManagedFiles)
        #expect(try String(contentsOf: handwritten, encoding: .utf8) == "// handwritten")
        #expect(!FileManager.default.fileExists(atPath: stale.path))
    }

    private static let marker = "// ☠️☠️☠️ This is generated code, modify at your own risk\n"

    /// A contract with every kind of generated Swift file.
    private func dynamicObjectPackage(at url: URL, includesDynamicObject: Bool = true) -> ApiPackage {
        let user = ApiTypeSchema.object(typeName: "User", properties: [.string("name")])
        let event = ApiTypeSchema.dynamicObject(typeName: "Event", objectTypes: [("user", "user", user.asRef)])
        return ApiPackage(name: "Example", targetDirUrl: url, modules: [
            ApiModule(name: "Admin", definitions: [
                ApiService(
                    name: "Users",
                    operations: [.get(name: "get", path: .relative("/users"), response: user.asRef)],
                    references: includesDynamicObject ? [user, event] : [user],
                )
            ])
        ])
    }

    @Test func `a dynamic object is regenerated, and its file is removed with the type`() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let file = root.appendingPathComponent("Admin/Users/Models/AdminUsers+Event.generated.swift")

        for _ in 1 ... 2 {
            try ApiPackageGenerator(package: dynamicObjectPackage(at: root)).write(outputPolicy: .replaceManagedFiles)
            #expect(FileManager.default.fileExists(atPath: file.path))
        }
        try ApiPackageGenerator(package: dynamicObjectPackage(at: root, includesDynamicObject: false)).write(outputPolicy: .replaceManagedFiles)
        #expect(!FileManager.default.fileExists(atPath: file.path))
    }

    @Test func `every file starts with the marker and has it once`() throws {
        for file in try ApiPackageGenerator(package: dynamicObjectPackage(at: URL(fileURLWithPath: "/unused"))).generatedFiles() {
            #expect(file.contents.hasPrefix(Self.marker))
            #expect(file.contents.components(separatedBy: Self.marker).count == 2, "\(file.relativePath)")
        }
    }

    /// Version 0.8.0 and older wrote dynamic objects without the marker.
    @Test(arguments: [true, false])
    func `an unmarked dynamic object of an older version is replaced or removed`(isStillDeclared: Bool) throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let file = root.appendingPathComponent("Admin/Users/Models/AdminUsers+Event.generated.swift")
        try ApiPackageGenerator(package: dynamicObjectPackage(at: root)).write()
        try String(contentsOf: file, encoding: .utf8).replacingOccurrences(of: Self.marker, with: "").write(to: file, atomically: true, encoding: .utf8)

        try ApiPackageGenerator(package: dynamicObjectPackage(at: root, includesDynamicObject: isStillDeclared)).write(outputPolicy: .replaceManagedFiles)

        #expect((try? String(contentsOf: file, encoding: .utf8).hasPrefix(Self.marker)) == (isStillDeclared ? true : nil))
    }

    /// The generator removes backend-only operations before it validates, so the tool must not validate before it.
    @Test func `the tool accepts a contract whose backend-only operations are invalid for a client`() async {
        await #expect(processExitsWith: .success) {
            let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
            let package = ApiPackage(name: "Example", targetDirUrl: root, modules: [
                ApiModule(name: "Admin", definitions: [
                    ApiService(name: "Users", operations: [
                        .get(name: "get", path: .relative("/users")),
                        // The client cannot open an event stream with an upload.
                        ApiOperation(
                            name: "Import",
                            method: .post,
                            path: .relative("/import"),
                            security: .unsecured,
                            parameters: [],
                            request: .multiPart(["file"]),
                            response: .eventStream(.eventStream(events: [.init("done")])),
                            acceptableStatuses: [200],
                            extraImports: [],
                        ).backendOnly()
                    ])
                ])
            ])
            try ApiPackageGenerator(package: package).write()
            try FileManager.default.removeItem(at: root)
            ApiGeneratorTool(package: package).execute([])
        }
    }

    @Test func `managed collision leaves destination unchanged`() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let generator = generator(at: root)
        let file = try #require(generator.generatedFiles().first)
        let collision = root.appendingPathComponent(file.relativePath)
        try FileManager.default.createDirectory(at: collision.deletingLastPathComponent(), withIntermediateDirectories: true)
        try "// handwritten".write(to: collision, atomically: true, encoding: .utf8)
        #expect(throws: (any Error).self) { try generator.write(outputPolicy: .replaceManagedFiles) }
        #expect(try String(contentsOf: collision, encoding: .utf8) == "// handwritten")
    }

    @Test func `never overwrite rejects even managed files`() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let generator = generator(at: root)
        try generator.write(outputPolicy: .neverOverwriteExisting)
        let file = try #require(generator.generatedFiles().first)
        let destination = root.appendingPathComponent(file.relativePath)
        let original = try String(contentsOf: destination, encoding: .utf8)
        #expect(throws: (any Error).self) { try generator.write(outputPolicy: .neverOverwriteExisting) }
        #expect(try String(contentsOf: destination, encoding: .utf8) == original)
    }

    @Test func `managed output rejects symlink directories without changing target`() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let output = root.appendingPathComponent("Output")
        let external = root.appendingPathComponent("Handwritten")
        try FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: external, withIntermediateDirectories: true)
        try FileManager.default.createSymbolicLink(at: output.appendingPathComponent("Shared"), withDestinationURL: external)
        #expect(throws: (any Error).self) { try generator(at: output).write(outputPolicy: .replaceManagedFiles) }
        #expect(try FileManager.default.contentsOfDirectory(atPath: external.path).isEmpty)
        #expect(try output.appendingPathComponent("Shared").resourceValues(forKeys: [.isSymbolicLinkKey]).isSymbolicLink == true)
    }

    private static let policies = [SwiftOutputPolicy.replaceDirectory, .replaceManagedFiles, .neverOverwriteExisting]

    @Test(arguments: policies)
    func `a file at the output directory is refused and kept`(policy: SwiftOutputPolicy) throws {
        let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: file) }
        try "notes".write(to: file, atomically: true, encoding: .utf8)

        let error = #expect(throws: ApiValidationError.self) { try generator(at: file).write(outputPolicy: policy) }

        #expect(error?.localizedDescription.contains("The output directory is a file") == true)
        #expect(try String(contentsOf: file, encoding: .utf8) == "notes")
    }

    @Test(arguments: policies)
    func `a linked output directory is written through`(policy: SwiftOutputPolicy) throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let target = root.appendingPathComponent("target")
        let link = root.appendingPathComponent("link")
        try FileManager.default.createDirectory(at: target, withIntermediateDirectories: true)
        try FileManager.default.createSymbolicLink(at: link, withDestinationURL: target)

        try generator(at: link).write(outputPolicy: policy)

        #expect(try FileManager.default.attributesOfItem(atPath: link.path)[.type] as? FileAttributeType == .typeSymbolicLink)
        for file in try generator(at: link).generatedFiles() {
            #expect(try String(contentsOf: target.appendingPathComponent(file.relativePath), encoding: .utf8) == file.contents)
        }
        #expect(try FileManager.default.contentsOfDirectory(atPath: root.path).sorted() == ["link", "target"])
    }

    /// The working directory belongs to the whole process, so each case runs in its own.
    @Test(arguments: [".", "generated"])
    func `the current directory is written to without replacing it`(path: String) async {
        await #expect(processExitsWith: .success) { [path] in
            let fileManager = FileManager.default
            let root = fileManager.temporaryDirectory.appendingPathComponent(UUID().uuidString)
            let current = root.appendingPathComponent("current")
            try fileManager.createDirectory(at: current, withIntermediateDirectories: true)
            #expect(fileManager.changeCurrentDirectoryPath(current.path))
            let identity = try fileManager.attributesOfItem(atPath: current.path)[.systemFileNumber] as? Int

            for policy in [SwiftOutputPolicy.replaceDirectory, .replaceManagedFiles] {
                let generator = ApiPackageGenerator(package: ApiPackage(name: "Example", targetDirUrl: URL(fileURLWithPath: path), modules: [], references: [
                    .object(typeName: "User", properties: [.string("name")])
                ]))
                try generator.write(outputPolicy: policy)
                #expect(fileManager.fileExists(atPath: "\(path)/Shared/User.generated.swift"))
            }

            #expect(try fileManager.attributesOfItem(atPath: ".")[.systemFileNumber] as? Int == identity)
            #expect(try fileManager.contentsOfDirectory(atPath: root.path) == ["current"])
            try fileManager.removeItem(at: root)
        }
    }

    @Test func `managed output removes the directories it empties and keeps the others`() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        try ApiPackageGenerator(package: dynamicObjectPackage(at: root)).write()
        try FileManager.default.createDirectory(at: root.appendingPathComponent("Empty"), withIntermediateDirectories: true)

        try generator(at: root).write(outputPolicy: .replaceManagedFiles)

        #expect(try FileManager.default.contentsOfDirectory(atPath: root.path).sorted() == ["Empty", "Shared"])
    }
}
