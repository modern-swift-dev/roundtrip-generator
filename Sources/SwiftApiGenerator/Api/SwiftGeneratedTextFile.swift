import Foundation

/// A rendered Swift source file, relative to the output directory.
public struct SwiftGeneratedTextFile: Sendable, Equatable {
    /// The path of the file inside the output directory, with `/` separators.
    public let relativePath: String
    /// The source code of the file.
    public let contents: String
}

/// Controls ownership of the Swift generator's destination.
public enum SwiftOutputPolicy: Sendable {
    /// Replace the entire contents of the directory. The destination must contain only generated files.
    case replaceDirectory
    /// Preserve handwritten files and replace or remove only marked generated Swift files.
    case replaceManagedFiles
    /// Preserve existing files and fail if any generated path already exists.
    case neverOverwriteExisting
}
