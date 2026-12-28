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
            try validateResponsesAreSendable()
            let directory = SwiftOutputDirectory()
            try render(to: directory)
            var files: [SwiftSourceFile] = []
            // A type can be registered more than once.
            for file in directory.files where !files.contains(file) {
                files.append(file)
            }
            let paths = GeneratedFiles.collidingPaths(files.map(\.relativePath))
            guard paths.isEmpty else {
                throw ApiValidationError.failed("Duplicate generated Swift file paths, ignoring case: \(paths)")
            }
            return try SwiftNameResolution.resolve(Self.withUniqueNames(files), externalNames: .swiftClient)
                // This is the only place that adds the marker, so no file can lack it.
                .map { SwiftGeneratedTextFile(relativePath: $0.relativePath, contents: GeneratedFiles.swiftClientMarker + "\n" + $0.contents) }
                .sorted { $0.relativePath < $1.relativePath }
        }
    }

    /// A response crosses isolation domains, which a class model cannot do. A Vapor server has no such limit.
    private func validateResponsesAreSendable() throws {
        for operation in package.modules.flatMap(\.definitions).flatMap(\.operations) {
            if let typeName = operation.response.swiftClassModelName {
                throw ApiValidationError.failed(
                    "Operation \(operation.name) responds with the class model \(typeName), but the Swift client needs responses that are Sendable; make it a value type, or give it the protocol @unchecked Sendable if it is safe to share",
                )
            }
        }
    }

    /// Numbers the files that have the name of an earlier one in another directory, because Swift does not compile a module with
    /// two files of one name. A model named `EventStreams` has the name of a file that supports the operations, for example.
    private static func withUniqueNames(_ files: [SwiftSourceFile]) -> [SwiftSourceFile] {
        var counts: [String: Int] = [:]
        return files.map { file in
            let name = file.relativePath.split(separator: "/").last.map { $0.lowercased() } ?? ""
            let count = counts[name, default: 0] + 1
            counts[name] = count
            guard count > 1 else {
                return file
            }
            return SwiftSourceFile(relativePath: file.relativePath.replacing(".generated.swift", with: "+\(count).generated.swift"), contents: file.contents)
        }
    }

    /// Generates the sources and writes them to the package's `targetDirUrl`.
    ///
    /// The new content is assembled in a staging directory next to the destination and then moved into
    /// place, so a failure leaves the previous output as it was.
    /// A destination that is a symbolic link to a directory is written through.
    ///
    /// - Parameter outputPolicy: What to do with files already in the destination. The default,
    ///   ``SwiftOutputPolicy/replaceDirectory``, deletes everything there, handwritten files included, but
    ///   refuses to delete the files of another generator.
    /// - Throws: `ApiValidationError` or another error from ``generatedFiles()`` or the file system. It is
    ///   also thrown when the destination is not a file URL or is a file, when a generated path already
    ///   exists, and, for policies that keep files, when a path inside the destination is a symbolic link.
    ///   `GeneratedFileOwnershipError` if another generator wrote a file that would be replaced or deleted.
    public func write(outputPolicy: SwiftOutputPolicy = .replaceDirectory) throws {
        guard package.targetDirUrl.isFileURL else {
            throw ApiValidationError.failed("Output directory must be a file URL: \(package.targetDirUrl)")
        }
        let files = try generatedFiles()
        let fileManager = FileManager.default
        // Resolved: writing goes through a symbolic link, and `.` has a parent directory.
        let destination = package.targetDirUrl.resolvingSymlinksInPath().standardizedFileURL
        guard !fileManager.fileExist(at: destination.path) else {
            throw ApiValidationError.failed("The output directory is a file: \(destination.path)")
        }
        let parent = destination.deletingLastPathComponent()
        let staging = parent.appendingPathComponent(".\(destination.lastPathComponent).tmp.\(UUID().uuidString)")
        try fileManager.createDirectory(at: parent, withIntermediateDirectories: true)
        defer { try? fileManager.removeItem(at: staging) }

        if outputPolicy != .replaceDirectory, fileManager.fileExists(atPath: destination.path) {
            try fileManager.copyItem(at: destination, to: staging)
            if outputPolicy == .replaceManagedFiles {
                for url in try Self.filePaths(in: staging).map(staging.appendingPathComponent) where try Self.isManaged(url) {
                    try fileManager.removeItem(at: url)
                    // A directory left empty would keep its name when only the case of a module's name changes.
                    var directory = url.deletingLastPathComponent()
                    while directory.path != staging.path, try fileManager.contentsOfDirectory(atPath: directory.path).isEmpty {
                        try fileManager.removeItem(at: directory)
                        directory.deleteLastPathComponent()
                    }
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
        let previous = parent.appendingPathComponent(".\(destination.lastPathComponent).old.\(UUID().uuidString)")
        try fileManager.createDirectory(at: previous, withIntermediateDirectories: true)
        try Self.replaceContents(of: destination, with: staging, movingPreviousTo: previous)
        try fileManager.removeItem(at: previous)
    }

    /// Swaps the contents and not the directory, which can be the working directory of this process or of a shell. The
    /// previous contents are put back if a move fails.
    private static func replaceContents(of destination: URL, with staging: URL, movingPreviousTo previous: URL) throws {
        var moves: [(from: URL, to: URL)] = []
        do {
            for (source, target) in [(destination, previous), (staging, destination)] {
                for name in try FileManager.default.contentsOfDirectory(atPath: source.path) {
                    let move = (from: source.appendingPathComponent(name), to: target.appendingPathComponent(name))
                    try FileManager.default.moveItem(at: move.from, to: move.to)
                    moves.append(move)
                }
            }
        } catch {
            for move in moves.reversed() {
                try? FileManager.default.moveItem(at: move.to, to: move.from)
            }
            throw error
        }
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
           let owner = GeneratedFiles.owner(of: contents), owner != .known(.swiftClient) {
            throw GeneratedFileOwnershipError(relativePath: path, generator: owner.name)
        }
    }

    private func render(to directory: SwiftOutputDirectory) throws {
        try ApiModuleGenerator(module: .init(name: "", definitions: [], references: package.references)).write(to: directory, imports: package.swiftImports)

        ApiTypeNameResolver.shared.push(module: "", types: package.references)
        defer { ApiTypeNameResolver.shared.pop() }

        let declaredTypeIDs = Set(package.declaredTypes.flatMap(\.withInlineTypes).compactMap(\.uuid))
        let modulesWithDefinitions = (package.modules + package.referencedModules).filter { !$0.definitions.isEmpty }
        if !package.modules.isEmpty {
            for module in package.modules {
                try ApiModuleGenerator(module: module, declaredTypeIDs: declaredTypeIDs).write(to: directory, imports: package.swiftImports)
            }
        }

        let operations = package.modules.flatMap(\.definitions).flatMap(\.operations)
        if operations.contains(where: { $0.response.eventStream != nil }) {
            EventStreamSupportGenerator(imports: package.swiftImports).write(to: directory)
        }
        if operations.contains(where: { $0.response.messageChannel != nil }) {
            MessageChannelSupportGenerator(imports: package.swiftImports).write(to: directory)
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
            JSONWireValueSupportGenerator().write(to: directory)
        }
        let setsHeaders = operations.contains { operation in
            operation.returnsPagedResults || operation.swiftRequestParameters.contains { $0.location == .header || $0.location == .cookie }
        }
        if setsHeaders {
            HeaderValueSupportGenerator(imports: package.swiftImports).write(to: directory)
        }
        if operations.contains(where: \.returnsPagedResults) {
            NextPageSupportGenerator(imports: package.swiftImports).write(to: directory)
        }

        if package.generateApiModules, !modulesWithDefinitions.isEmpty {
            ApiPackageServiceGenerator(package: package).write(to: directory)
        }

        // Dynamic objects can be declared inline at any depth, so the rendered files tell best whether one needs the type.
        if directory.files.contains(where: { $0.contents.contains("case garbage(\(SwiftJSONValue.typeName))") }) {
            JSONValueSupportGenerator().write(to: directory)
        }
    }
}
