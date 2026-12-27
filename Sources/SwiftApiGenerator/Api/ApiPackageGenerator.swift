import Foundation
import GeneratorBuilder
import GeneratorModels

/// Renders the Swift REST client of an API package.
///
/// The client never includes operations marked backend-only. A package with API majors must first be
/// resolved, for example with `package.major(.v1)`.
public struct ApiPackageGenerator {
    /// The package to generate, with backend-only operations already removed.
    public let package: ApiPackage

    /// Creates a generator for the client-facing part of `package`.
    public init(package: ApiPackage) {
        self.package = package.clientAudiencePackage
    }

    /// Render sources without creating or changing the destination directory.
    public func generatedFiles() throws -> [SwiftGeneratedTextFile] {
        try package.requireResolvedMajors()
        return try ApiTypeNameResolver.shared.withExclusiveAccess {
            try ApiPackageValidator(package: package).validate()
            let directory = FileManager.default.temporaryDirectory.resolvingSymlinksInPath().appendingPathComponent(UUID().uuidString)
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            defer { try? FileManager.default.removeItem(at: directory) }
            try render(to: directory)
            // The emitters leave the marker out, so that no file can lack it.
            return try Self.filePaths(in: directory).map { path in
                try SwiftGeneratedTextFile(
                    relativePath: path,
                    contents: GeneratedFiles.swiftClientMarker + "\n" + String(contentsOf: directory.appendingPathComponent(path), encoding: .utf8),
                )
            }.sorted { $0.relativePath < $1.relativePath }
        }
    }

    /// Generates the sources and writes them to the package's `targetDirUrl`.
    ///
    /// The new content is assembled in a staging directory next to the destination and then moved into
    /// place, so a failure leaves the previous output as it was.
    ///
    /// - Parameter outputPolicy: What to do with files already in the destination. The default,
    ///   ``SwiftOutputPolicy/replaceDirectory``, deletes everything there, handwritten files included, but
    ///   refuses to delete the files of another generator.
    /// - Throws: `ApiValidationError` or another error from ``generatedFiles()`` or the file system. It is
    ///   also thrown when the destination is not a file URL, when a generated path already exists, and, for
    ///   policies that keep files, when the destination or a path inside it is a symbolic link.
    ///   `GeneratedFileOwnershipError` if another generator wrote a file that would be replaced or deleted.
    public func write(outputPolicy: SwiftOutputPolicy = .replaceDirectory) throws {
        guard package.targetDirUrl.isFileURL else {
            throw ApiValidationError.failed("Output directory must be a file URL: \(package.targetDirUrl)")
        }
        let files = try generatedFiles()
        let fileManager = FileManager.default
        let destination = package.targetDirUrl
        let parent = destination.deletingLastPathComponent()
        let staging = parent.appendingPathComponent(".\(destination.lastPathComponent).tmp.\(UUID().uuidString)")
        try fileManager.createDirectory(at: parent, withIntermediateDirectories: true)
        defer { try? fileManager.removeItem(at: staging) }

        if outputPolicy != .replaceDirectory, fileManager.fileExists(atPath: destination.path) {
            guard try destination.resourceValues(forKeys: [.isSymbolicLinkKey]).isSymbolicLink != true else {
                throw ApiValidationError.failed("Managed output directory cannot be a symbolic link: \(destination.path)")
            }
            try fileManager.copyItem(at: destination, to: staging)
            if outputPolicy == .replaceManagedFiles {
                for url in try Self.filePaths(in: staging).map(staging.appendingPathComponent) where try Self.isManaged(url) {
                    try fileManager.removeItem(at: url)
                }
            }
        } else {
            if fileManager.fileExists(atPath: destination.path) {
                for path in try Self.filePaths(in: destination) {
                    try Self.requireOwnFile(path, in: destination)
                }
            }
            try fileManager.createDirectory(at: staging, withIntermediateDirectories: true)
        }

        for file in files {
            let url = staging.appendingPathComponent(file.relativePath)
            var ancestor = url
            while ancestor.path != staging.path {
                if let values = try? ancestor.resourceValues(forKeys: [.isSymbolicLinkKey]), values.isSymbolicLink == true {
                    throw ApiValidationError.failed("Generated output cannot traverse a symbolic link: \(file.relativePath)")
                }
                ancestor.deleteLastPathComponent()
            }
            guard !fileManager.fileExists(atPath: url.path) else {
                try Self.requireOwnFile(file.relativePath, in: staging)
                throw ApiValidationError.failed("Generated output collides with an existing file: \(file.relativePath)")
            }
            try fileManager.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            try file.contents.write(to: url, atomically: true, encoding: .utf8)
        }
        guard fileManager.fileExists(atPath: destination.path) else {
            try fileManager.moveItem(at: staging, to: destination)
            return
        }
        // Swap with two renames rather than `replaceItemAt`, which fails on Linux when the destination is a
        // non-empty directory. The previous output is restored if the second rename fails.
        let previous = parent.appendingPathComponent(".\(destination.lastPathComponent).old.\(UUID().uuidString)")
        try fileManager.moveItem(at: destination, to: previous)
        do {
            try fileManager.moveItem(at: staging, to: destination)
        } catch {
            try? fileManager.moveItem(at: previous, to: destination)
            throw error
        }
        try fileManager.removeItem(at: previous)
    }

    /// The files below `directory`, without following symbolic links.
    private static func filePaths(in directory: URL) throws -> [String] {
        try FileManager.default.subpathsOfDirectory(atPath: directory.path).filter { path in
            let attributes = try FileManager.default.attributesOfItem(atPath: directory.appendingPathComponent(path).path)
            return attributes[.type] as? FileAttributeType == .typeRegular
        }
    }

    private static func isManaged(_ url: URL) throws -> Bool {
        guard url.lastPathComponent.hasSuffix(".generated.swift") else {
            return false
        }
        let contents = try String(contentsOf: url, encoding: .utf8)
        return contents.contains(GeneratedFiles.swiftClientMarker) || isUnmarkedDynamicObject(contents)
    }

    /// Versions before the marker was added to every file wrote dynamic objects without it.
    private static func isUnmarkedDynamicObject(_ contents: String) -> Bool {
        contents.contains("/// The list of supported object types") && contents.contains("enum ObjectType: String, Codable")
    }

    /// Refuses to replace or delete a file that another generator wrote.
    private static func requireOwnFile(_ path: String, in directory: URL) throws {
        if let contents = try? String(contentsOf: directory.appendingPathComponent(path), encoding: .utf8),
           let owner = GeneratedFiles.owner(of: contents), owner != GeneratedFiles.Generator.swiftClient.rawValue {
            throw GeneratedFileOwnershipError(relativePath: path, generator: owner)
        }
    }

    private func render(to tempUrl: URL) throws {
        try ApiModuleGenerator(module: .init(name: "", definitions: [], references: package.references)).write(to: tempUrl, imports: package.swiftImports)

        ApiTypeNameResolver.shared.push(module: "", types: package.references)
        defer { ApiTypeNameResolver.shared.pop() }

        let modulesWithDefinitions = (package.modules + package.referencedModules).filter { !$0.definitions.isEmpty }
        if !package.modules.isEmpty {
            for module in package.modules {
                try ApiModuleGenerator(module: module).write(to: tempUrl, imports: package.swiftImports)
            }
        }

        let operations = package.modules.flatMap(\.definitions).flatMap(\.operations)
        if operations.contains(where: { $0.response.eventStream != nil }) {
            try EventStreamSupportGenerator(imports: package.swiftImports).write(to: tempUrl)
        }
        if operations.contains(where: { $0.response.messageChannel != nil }) {
            try MessageChannelSupportGenerator(imports: package.swiftImports).write(to: tempUrl)
        }
        let usesWireValue = operations.contains { operation in
            operation.request.isJson || operation.response.messageChannel != nil || operation.expandedParameters.contains {
                if case .dateTime = $0.dataType {
                    true
                } else {
                    false
                }
            }
        }
        if usesWireValue {
            try JSONWireValueSupportGenerator().write(to: tempUrl)
        }
        let setsHeaders = operations.contains { operation in
            operation.returnsPagedResults || operation.swiftRequestParameters.contains { $0.location == .header || $0.location == .cookie }
        }
        if setsHeaders {
            try HeaderValueSupportGenerator(imports: package.swiftImports).write(to: tempUrl)
        }
        if operations.contains(where: \.returnsPagedResults) {
            try NextPageSupportGenerator(imports: package.swiftImports).write(to: tempUrl)
        }

        if package.generateApiModules, !modulesWithDefinitions.isEmpty {
            try ApiPackageServiceGenerator(package: package).write(url: tempUrl)
        }
    }
}
