import Foundation

/// How every generator writes its files and removes the ones it no longer writes, without touching files it does not own.
package enum GeneratedFiles {
    package enum Failure: Error {
        case invalidRelativePath
        case refusingToOverwriteUserFile
    }

    /// The generators that write files, named after their library. Generated files carry the name in their marker.
    package enum Generator: String {
        case swiftClient = "SwiftApiGenerator"
        case vapor = "SwiftVaporGenerator"
        case kotlinMultiplatform = "KotlinApiGenerator"
        case android = "KotlinAndroidApiGenerator"
        case springBoot = "KotlinSpringBootGenerator"
        case typeScriptClient = "TypeScriptApiGenerator"
        case express = "TypeScriptBackendGenerator"
        case openApi = "OpenApiYamlGenerator"
    }

    /// The generator that the marker of a file names.
    package enum Owner: Equatable {
        case known(Generator)
        /// A generator that this version does not have, such as one of a newer version.
        case unknown(String)

        fileprivate init(name: String) {
            self = Generator(rawValue: name).map(Self.known) ?? .unknown(name)
        }

        /// The library of the generator.
        package var name: String {
            switch self {
                case let .known(generator): generator.rawValue
                case let .unknown(name): name
            }
        }
    }

    /// What the Swift client writes in the first line of its files instead of the marker of the other generators.
    package static let swiftClientMarker = "// ☠️☠️☠️ This is generated code, modify at your own risk"

    private static let markerText = "Generated code. Do not edit."

    package static let header = "// \(markerText)"

    /// How one of the first lines of a generated file starts, depending on its format.
    private static let markers = [
        header,
        "# \(markerText)",
        "<!-- \(markerText)",
        "\"x-generated\": \"\(markerText)"
    ]

    /// The components of a path that stays inside the output directory, or `nil`.
    package static func pathComponents(_ relativePath: String) -> [String]? {
        let components = relativePath.split(separator: "/").map(String.init)
        guard !relativePath.hasPrefix("/"), !components.isEmpty, !components.contains("..") else {
            return nil
        }
        return components
    }

    /// The paths that cannot all be written, sorted: those that are the same when case is ignored, as on the default file
    /// systems of macOS and Windows, and those that are both a file and a directory. Every platform refuses the same ones.
    package static func collidingPaths(_ relativePaths: [String]) -> [String] {
        let pathsByName = Dictionary(grouping: relativePaths) { $0.lowercased() }
        var colliding: Set<String> = []
        for (name, paths) in pathsByName {
            if paths.count > 1 {
                colliding.formUnion(paths)
            }
            var directory = name.split(separator: "/").dropLast()
            while !directory.isEmpty {
                if let files = pathsByName[directory.joined(separator: "/")] {
                    colliding.formUnion(files + paths)
                }
                directory.removeLast()
            }
        }
        return colliding.sorted()
    }

    /// Removes trailing whitespace and ends the file with a single newline.
    package static func normalized(_ contents: String) -> String {
        contents
            .split(separator: "\n", omittingEmptySubsequences: false)
            .map { line in
                String(line.reversed().drop { $0 == " " || $0 == "\t" }.reversed())
            }
            .joined(separator: "\n")
            .trimmingCharacters(in: .newlines) + "\n"
    }

    /// The text of a file of `generator`: normalized, and with the generator's name in its marker, if it has one.
    package static func contents(_ contents: String, of generator: Generator) -> String {
        var lines = normalized(contents).split(separator: "\n", omittingEmptySubsequences: false).map(String.init)
        if let index = markerIndex(in: lines), !lines[index].contains(ownerPrefix) {
            lines[index] = lines[index].replacingOccurrences(of: markerText, with: "\(markerText)\(ownerPrefix)\(generator.rawValue).")
        }
        return lines.joined(separator: "\n")
    }

    /// The generator that wrote a file. It is `nil` for a file that is not generated, and for one written before
    /// markers named the generator.
    package static func owner(of contents: String) -> Owner? {
        let lines = contents.split(separator: "\n", omittingEmptySubsequences: false).prefix(markerLines).map(String.init)
        if lines.contains(where: { $0.hasPrefix(swiftClientMarker) }) {
            return .known(.swiftClient)
        }
        guard let index = markerIndex(in: lines), let prefix = lines[index].range(of: markerText + ownerPrefix) else {
            return nil
        }
        return Owner(name: String(lines[index][prefix.upperBound...].prefix { $0.isLetter || $0.isNumber }))
    }

    /// Writes a file of `generator` inside `directoryURL`. An existing file is replaced only if it is generated, no other
    /// generator wrote it, and `replacesGeneratedFiles` allows it.
    package static func write(
        _ contents: String,
        to relativePath: String,
        in directoryURL: URL,
        generator: Generator,
        replacesGeneratedFiles: Bool,
    ) throws {
        guard let components = pathComponents(relativePath) else {
            throw Failure.invalidRelativePath
        }
        // Created before it is resolved: a link is resolved only when the path it is part of exists.
        try FileManager.default.createDirectory(at: directoryURL, withIntermediateDirectories: true)
        let directoryURL = directoryURL.resolvingSymlinksInPath().standardizedFileURL
        var fileURL = directoryURL
        for component in components {
            fileURL.appendPathComponent(component)
            // Checked at each level, for the same reason.
            guard self.relativePath(of: fileURL, in: directoryURL) != nil else {
                throw Failure.invalidRelativePath
            }
        }
        if FileManager.default.fileExists(atPath: fileURL.path) {
            let existing = (try? String(contentsOf: fileURL, encoding: .utf8)) ?? ""
            if let owner = owner(of: existing), owner != .known(generator) {
                throw GeneratedFileOwnershipError(relativePath: relativePath, generator: owner.name)
            }
            guard replacesGeneratedFiles, isGenerated(existing) else {
                throw Failure.refusingToOverwriteUserFile
            }
            // A file system that ignores case also finds the file under a name in another case, and would keep that name.
            if try !FileManager.default.contentsOfDirectory(atPath: fileURL.deletingLastPathComponent().path).contains(fileURL.lastPathComponent) {
                try FileManager.default.removeItem(at: fileURL)
            }
        }
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data(contents.utf8).write(to: fileURL, options: [.atomic])
    }

    /// Removes the generated source files of `relativeDirectory` that are not in `relativePaths` and that `isOwned` accepts.
    /// Files of another generator are kept. Another run of the same generator may share the output directory, so the caller
    /// names only what it owns itself, by path and contents.
    package static func removeStale(
        in relativeDirectory: String,
        of directoryURL: URL,
        generator: Generator,
        includingSubdirectories: Bool = true,
        keeping relativePaths: some Sequence<String>,
        where isOwned: (_ relativePath: String, _ contents: String) -> Bool = { _, _ in true },
    ) throws {
        let kept = Dictionary(relativePaths.map { ($0.lowercased(), $0) }) { first, _ in first }
        let root = relativeDirectory.split(separator: "/").reduce(directoryURL) { $0.appendingPathComponent(String($1)) }
        let enumerator = FileManager.default.enumerator(
            at: root,
            includingPropertiesForKeys: nil,
            options: includingSubdirectories ? [] : [.skipsSubdirectoryDescendants],
        )
        while let fileURL = enumerator?.nextObject() as? URL {
            guard let relativePath = relativePath(of: fileURL, in: directoryURL),
                  let contents = try? String(contentsOf: fileURL, encoding: .utf8),
                  contents.hasPrefix(header),
                  [nil, .known(generator)].contains(owner(of: contents)),
                  isOwned(relativePath, contents) else {
                continue
            }
            // `UserId.kt` is stale next to `UserID.kt`, unless the file system ignores case and both are the same file.
            if let path = kept[relativePath.lowercased()], try path == relativePath || isSameFile(directoryURL.appendingPathComponent(path), fileURL) {
                continue
            }
            try FileManager.default.removeItem(at: fileURL)
        }
    }

    private static func isSameFile(_ first: URL, _ second: URL) throws -> Bool {
        let first = try FileManager.default.attributesOfItem(atPath: first.path)
        let second = try FileManager.default.attributesOfItem(atPath: second.path)
        return first[.systemNumber] as? Int == second[.systemNumber] as? Int
            && first[.systemFileNumber] as? Int == second[.systemFileNumber] as? Int
    }

    /// How many lines at the start of a file can hold the marker.
    private static let markerLines = 24

    private static let ownerPrefix = " Generator: "

    private static func isGenerated(_ contents: String) -> Bool {
        markerIndex(in: contents.split(separator: "\n", omittingEmptySubsequences: false).prefix(markerLines).map(String.init)) != nil
    }

    private static func markerIndex(in lines: [String]) -> Int? {
        lines.prefix(markerLines).firstIndex { line in
            let line = line.trimmingCharacters(in: .whitespaces)
            return markers.contains(where: line.hasPrefix)
        }
    }

    /// The path of `url` in `directoryURL`, or `nil` when it leads out of it, for example through a symbolic link.
    private static func relativePath(of url: URL, in directoryURL: URL) -> String? {
        let directory = directoryURL.resolvingSymlinksInPath().standardizedFileURL.path + "/"
        let path = url.resolvingSymlinksInPath().standardizedFileURL.path
        guard (path + "/").hasPrefix(directory) else {
            return nil
        }
        return String(path.dropFirst(directory.count))
    }
}

/// Thrown when a generator would replace or delete a file that another generator wrote.
///
/// Give each generator its own output directory, or its own source directory or package inside a shared one.
public struct GeneratedFileOwnershipError: Error, Equatable, LocalizedError {
    /// The path of the file, relative to the output directory.
    public let relativePath: String
    /// The library whose generator wrote the file, such as `TypeScriptBackendGenerator`.
    public let generator: String

    /// Creates an error for a file and the library whose generator wrote it.
    public init(relativePath: String, generator: String) {
        self.relativePath = relativePath
        self.generator = generator
    }

    /// A message naming the file and the generator that wrote it.
    public var errorDescription: String? {
        "Refusing to replace \(relativePath): \(generator) generated it. Give each generator its own output directory"
    }
}
