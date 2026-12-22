import Foundation

/// How every generator writes its files and removes the ones it no longer writes, without touching files it does not own.
package enum GeneratedFiles {
    package enum Failure: Error {
        case invalidRelativePath
        case refusingToOverwriteUserFile
    }

    package static let header = "// Generated code. Do not edit."

    /// What generated files carry in one of their first lines, depending on their format.
    private static let markers = [
        header,
        "# Generated code. Do not edit.",
        "<!-- Generated code. Do not edit. -->",
        "\"x-generated\": \"Generated code. Do not edit.\""
    ]

    /// The components of a path that stays inside the output directory, or `nil`.
    package static func pathComponents(_ relativePath: String) -> [String]? {
        let components = relativePath.split(separator: "/").map(String.init)
        guard !relativePath.hasPrefix("/"), !components.isEmpty, !components.contains("..") else {
            return nil
        }
        return components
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

    /// Writes a file inside `directoryURL`. An existing file is replaced only if it is generated and `replacesGeneratedFiles` allows it.
    package static func write(_ contents: String, to relativePath: String, in directoryURL: URL, replacesGeneratedFiles: Bool) throws {
        guard let components = pathComponents(relativePath) else {
            throw Failure.invalidRelativePath
        }
        var fileURL = directoryURL
        for component in components {
            fileURL.appendPathComponent(component)
            // Checked at each level: a link is resolved only when the path it is part of exists.
            guard self.relativePath(of: fileURL, in: directoryURL) != nil else {
                throw Failure.invalidRelativePath
            }
        }
        if FileManager.default.fileExists(atPath: fileURL.path) {
            let existing = (try? String(contentsOf: fileURL, encoding: .utf8)) ?? ""
            guard replacesGeneratedFiles, isGenerated(existing) else {
                throw Failure.refusingToOverwriteUserFile
            }
        }
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data(contents.utf8).write(to: fileURL, options: [.atomic])
    }

    /// Removes the generated source files of `relativeDirectory` that are not in `relativePaths` and that `isOwned` accepts.
    /// Another generator may share the output directory, so the caller names only what it owns itself.
    package static func removeStale(
        in relativeDirectory: String,
        of directoryURL: URL,
        includingSubdirectories: Bool = true,
        keeping relativePaths: some Sequence<String>,
        where isOwned: (_ relativePath: String) -> Bool = { _ in true },
    ) throws {
        let kept = Set(relativePaths)
        let root = relativeDirectory.split(separator: "/").reduce(directoryURL) { $0.appendingPathComponent(String($1)) }
        let enumerator = FileManager.default.enumerator(
            at: root,
            includingPropertiesForKeys: nil,
            options: includingSubdirectories ? [] : [.skipsSubdirectoryDescendants],
        )
        while let fileURL = enumerator?.nextObject() as? URL {
            guard let relativePath = relativePath(of: fileURL, in: directoryURL),
                  !kept.contains(relativePath),
                  isOwned(relativePath),
                  let contents = try? String(contentsOf: fileURL, encoding: .utf8),
                  contents.hasPrefix(header) else {
                continue
            }
            try FileManager.default.removeItem(at: fileURL)
        }
    }

    private static func isGenerated(_ contents: String) -> Bool {
        contents.split(separator: "\n", omittingEmptySubsequences: false).prefix(24).contains { line in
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
