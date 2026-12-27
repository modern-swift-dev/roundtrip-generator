import GeneratorBuilder

/// A directory that collects rendered files. Nothing is written to disk, where one of two files whose names differ only in
/// case could replace the other.
struct SwiftOutputDirectory {
    private final class Files {
        var all: [SwiftGeneratedTextFile] = []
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
    var files: [SwiftGeneratedTextFile] {
        collected.all
    }

    func directory(_ name: String) -> Self {
        Self(path: "\(path)\(name)/", collected: collected)
    }

    /// Adds a file. This is the only place that adds the marker, so no file can lack it.
    func add(_ node: any Node, named name: String) {
        collected.all.append(SwiftGeneratedTextFile(
            relativePath: path + name,
            contents: GeneratedFiles.swiftClientMarker + "\n" + node.toString(),
        ))
    }
}
