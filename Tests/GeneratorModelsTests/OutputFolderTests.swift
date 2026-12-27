import Foundation
import GeneratorBuilder
import GeneratorModels
import KotlinAndroidApiGenerator
import KotlinApiGenerator
import KotlinSpringBootGenerator
import OpenApiYamlGenerator
import SwiftApiGenerator
import SwiftVaporGenerator
import Testing
import TypeScriptApiGenerator
import TypeScriptBackendGenerator

/// Every generator that writes files, with its default options.
enum OutputGenerator: CaseIterable {
    case swift
    case vapor
    case kotlin
    case android
    case spring
    case typeScript
    case express
    case openApi

    /// The library that contains the generator.
    var name: String {
        switch self {
            case .swift: "SwiftApiGenerator"
            case .vapor: "SwiftVaporGenerator"
            case .kotlin: "KotlinApiGenerator"
            case .android: "KotlinAndroidApiGenerator"
            case .spring: "KotlinSpringBootGenerator"
            case .typeScript: "TypeScriptApiGenerator"
            case .express: "TypeScriptBackendGenerator"
            case .openApi: "OpenApiYamlGenerator"
        }
    }

    func write(_ package: ApiPackage) throws {
        switch self {
            case .swift: try ApiPackageGenerator(package: package).write(outputPolicy: .replaceManagedFiles)
            case .vapor: try SwiftVaporApiPackageGenerator(package: package).write()
            case .kotlin: try KotlinApiPackageGenerator(package: package).write()
            case .android: try KotlinAndroidApiPackageGenerator(package: package).write()
            case .spring: try KotlinSpringBootApiPackageGenerator(package: package).write()
            case .typeScript: try TypeScriptApiPackageGenerator(package: package).write()
            case .express: try TypeScriptBackendApiPackageGenerator(package: package).write()
            case .openApi: try OpenApiYamlPackageGenerator(package: package).write()
        }
    }

    func generatedPaths(_ package: ApiPackage) throws -> [String] {
        switch self {
            case .swift: try ApiPackageGenerator(package: package).generatedFiles().map(\.relativePath)
            case .vapor: try SwiftVaporApiPackageGenerator(package: package).generatedFiles().map(\.relativePath)
            case .kotlin: try KotlinApiPackageGenerator(package: package).generatedFiles().map(\.relativePath)
            case .android: try KotlinAndroidApiPackageGenerator(package: package).generatedFiles().map(\.relativePath)
            case .spring: try KotlinSpringBootApiPackageGenerator(package: package).generatedFiles().map(\.relativePath)
            case .typeScript: try TypeScriptApiPackageGenerator(package: package).generatedFiles().map(\.relativePath)
            case .express: try TypeScriptBackendApiPackageGenerator(package: package).generatedFiles().map(\.relativePath)
            case .openApi: try OpenApiYamlPackageGenerator(package: package).generatedFiles().map(\.relativePath)
        }
    }
}

/// Runs `body` with an empty directory that is deleted afterwards.
func withTemporaryDirectory(_ body: (_ directory: URL) throws -> Void) throws {
    let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: directory) }
    try body(directory)
}

/// The paths of the files below `directory`, sorted.
func filePaths(in directory: URL) throws -> [String] {
    try FileManager.default.subpathsOfDirectory(atPath: directory.path).filter { path in
        var isDirectory: ObjCBool = false
        return FileManager.default.fileExists(atPath: directory.appendingPathComponent(path).path, isDirectory: &isDirectory) && !isDirectory.boolValue
    }.sorted()
}

struct OutputFolderTests {
    private func package(in directory: URL) -> ApiPackage {
        let user = ApiTypeSchema.object(typeName: "User", properties: [.string("name")])
        let event = ApiTypeSchema.dynamicObject(typeName: "Event", objectTypes: [("user", "user", user.asRef)])
        return ApiPackage(name: "Api", targetDirUrl: directory, modules: [
            ApiModule(name: "Admin", definitions: [
                ApiService(name: "Users", operations: [.get(name: "get", path: .relative("/users"), response: event.asRef)], references: [user, event])
            ])
        ])
    }

    @Test(arguments: OutputGenerator.allCases, [false, true])
    func `a folder below a symbolic link is written to and regenerated`(generator: OutputGenerator, exists: Bool) throws {
        try withTemporaryDirectory { root in
            let real = root.appendingPathComponent("real", isDirectory: true)
            try FileManager.default.createDirectory(at: real, withIntermediateDirectories: true)
            let link = root.appendingPathComponent("link")
            try FileManager.default.createSymbolicLink(at: link, withDestinationURL: real)
            if exists {
                try FileManager.default.createDirectory(at: real.appendingPathComponent("output"), withIntermediateDirectories: true)
            }
            let package = package(in: link.appendingPathComponent("output"))

            try generator.write(package)
            try generator.write(package)

            #expect(try filePaths(in: real.appendingPathComponent("output")) == generator.generatedPaths(package).sorted())
        }
    }

    /// Commands such as `swift run` report the current directory of `/tmp` like this on macOS.
    @Test(arguments: OutputGenerator.allCases, [false, true])
    func `a folder below private tmp is written to`(generator: OutputGenerator, exists: Bool) throws {
        let directory = URL(fileURLWithPath: FileManager.default.fileExists(atPath: "/private/tmp") ? "/private/tmp" : "/tmp")
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        if exists {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        }
        let package = package(in: directory)

        try generator.write(package)

        #expect(try filePaths(in: directory) == generator.generatedPaths(package).sorted())
    }

    @Test(arguments: OutputGenerator.allCases)
    func `files of another generator are not overwritten`(generator: OutputGenerator) throws {
        let other: OutputGenerator = generator == .vapor ? .kotlin : .vapor
        try withTemporaryDirectory { directory in
            let package = package(in: directory)
            try other.write(package)
            let foreignFile = try directory.appendingPathComponent(#require(other.generatedPaths(package).last))
            let contents = try String(contentsOf: foreignFile, encoding: .utf8)
            // Put it where the generator writes.
            let path = try #require(generator.generatedPaths(package).last)
            let destination = directory.appendingPathComponent("target")
            let file = destination.appendingPathComponent(path)
            try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
            try contents.write(to: file, atomically: true, encoding: .utf8)

            #expect(throws: GeneratedFileOwnershipError(relativePath: path, generator: other.name)) {
                try generator.write(package.output(to: destination))
            }
            #expect(try String(contentsOf: file, encoding: .utf8) == contents)
        }
    }

    @Test(arguments: [(OutputGenerator.typeScript, OutputGenerator.express), (.express, .typeScript), (.kotlin, .android), (.android, .kotlin), (.spring, .kotlin)])
    func `two generators do not share one folder silently`(first: OutputGenerator, second: OutputGenerator) throws {
        try withTemporaryDirectory { directory in
            let package = package(in: directory)
            try first.write(package)
            let before = try filePaths(in: directory).map { try String(contentsOf: directory.appendingPathComponent($0), encoding: .utf8) }

            let error = #expect(throws: GeneratedFileOwnershipError.self) { try second.write(package) }

            #expect(error?.generator == first.name)
            #expect(error?.localizedDescription.contains(first.name) == true)
            #expect(try filePaths(in: directory).map { try String(contentsOf: directory.appendingPathComponent($0), encoding: .utf8) } == before)
        }
    }

    @Test func `replacing the Swift client's directory keeps the files of another generator`() throws {
        try withTemporaryDirectory { directory in
            let package = package(in: directory)
            try OutputGenerator.express.write(package)
            let before = try filePaths(in: directory)

            let error = #expect(throws: GeneratedFileOwnershipError.self) { try ApiPackageGenerator(package: package).write() }

            #expect(error?.generator == "TypeScriptBackendGenerator")
            #expect(try filePaths(in: directory) == before)
        }
    }

    /// Files written before the marker named its generator can belong to any of them.
    @Test(arguments: OutputGenerator.allCases)
    func `output of an older version is regenerated`(generator: OutputGenerator) throws {
        try withTemporaryDirectory { directory in
            let package = package(in: directory)
            try generator.write(package)
            for path in try filePaths(in: directory) {
                let url = directory.appendingPathComponent(path)
                let contents = try String(contentsOf: url, encoding: .utf8)
                try contents.replacingOccurrences(of: " Generator: \(generator.name).", with: "").write(to: url, atomically: true, encoding: .utf8)
            }

            try generator.write(package)

            #expect(try filePaths(in: directory) == generator.generatedPaths(package).sorted())
        }
    }
}
