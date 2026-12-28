import GeneratorBuilder

/// A directory that collects rendered files. Nothing is written to disk, where one of two files whose names differ only in
/// case could replace the other.
struct SwiftOutputDirectory {
    private final class Files {
        var all: [SwiftSourceFile] = []
    }

    private let path: String
    private let collected: Files

    /// Creates the empty root directory.
    init() {
        path = ""
        collected = Files()
    }

    private init(path: String, collected: Files) {
        self.path = path
        self.collected = collected
    }

    /// The files of the root directory and every directory in it.
    var files: [SwiftSourceFile] {
        collected.all
    }

    func directory(_ name: String) -> Self {
        Self(path: "\(path)\(name)/", collected: collected)
    }

    /// Adds a file whose type names are not resolved yet, see ``SwiftNameResolution``.
    func add(_ node: any Node, named name: String) {
        let code = (node as? SwiftSyntaxNode)?.markedCode ?? node.toString()
        collected.all.append(SwiftSourceFile(relativePath: path + name, contents: code))
    }
}
