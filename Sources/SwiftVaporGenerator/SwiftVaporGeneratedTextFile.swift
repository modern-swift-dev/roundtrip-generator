import Foundation
import GeneratorBuilder
import SwiftBasicFormat
import SwiftSyntax

/// An error writing a generated file.
public enum SwiftVaporGeneratedTextFileError: Error, Equatable, LocalizedError {
    /// The path is absolute, is empty, contains `..`, or leads outside the output directory through a
    /// symbolic link.
    case invalidRelativePath(String)
    /// A file exists at the path and either is not marked as generated or the overwrite policy is
    /// ``SwiftVaporGeneratedFileOverwritePolicy/neverOverwriteExisting``.
    case refusingToOverwriteUserFile(String)

    /// A message naming the rejected path.
    public var errorDescription: String? {
        switch self {
            case let .invalidRelativePath(path):
                "Invalid generated Swift Vapor file path: \(path)"
            case let .refusingToOverwriteUserFile(path):
                "Refusing to overwrite user-owned Swift Vapor file: \(path)"
        }
    }
}

/// One rendered file of a Vapor server, relative to the output directory.
public struct SwiftVaporGeneratedTextFile: Sendable, Equatable {
    /// The line that marks a generated Swift file as safe to replace.
    public static let managedHeader = "// Generated code. Do not edit."
    /// The same marker for files with `#` comments, such as the Dockerfile.
    public static let managedCommentHeader = "# Generated code. Do not edit."

    /// The path of the file inside the output directory, with `/` separators.
    public let relativePath: String
    /// The content of the file.
    public let contents: String

    /// Creates a file, trimming trailing whitespace from each line and ending with one newline.
    ///
    /// The marker is not added: include ``managedHeader`` or ``managedCommentHeader`` near the top of
    /// `contents` if the file is to be replaced later.
    public init(relativePath: String, contents: String) {
        self.relativePath = relativePath
        self.contents = GeneratedFiles.contents(contents, of: .vapor)
    }

    init(relativePath: String, syntax: SourceFileSyntax) {
        precondition(!syntax.hasError, "Invalid generated Swift syntax in \(relativePath)")
        self.init(relativePath: relativePath, contents: syntax.formatted().description)
    }

    /// Writes the file, replacing an existing one only if it is marked as generated.
    ///
    /// - Parameter directoryURL: The output directory.
    /// - Throws: ``SwiftVaporGeneratedTextFileError``, `GeneratedFileOwnershipError`, or a file system error.
    public func write(to directoryURL: URL) throws {
        try write(to: directoryURL, overwritePolicy: .replaceManagedFiles)
    }

    /// Writes the file under `directoryURL`, creating intermediate directories.
    ///
    /// - Parameters:
    ///   - directoryURL: The output directory.
    ///   - overwritePolicy: Whether an existing generated file may be replaced. A file that is not marked
    ///     as generated is never replaced.
    /// - Throws: ``SwiftVaporGeneratedTextFileError``, `GeneratedFileOwnershipError`, or a file system error.
    public func write(to directoryURL: URL, overwritePolicy: SwiftVaporGeneratedFileOverwritePolicy) throws {
        do {
            try GeneratedFiles.write(
                contents,
                to: relativePath,
                in: directoryURL,
                generator: .vapor,
                replacesGeneratedFiles: overwritePolicy == .replaceManagedFiles,
            )
        } catch GeneratedFiles.Failure.invalidRelativePath {
            throw SwiftVaporGeneratedTextFileError.invalidRelativePath(relativePath)
        } catch GeneratedFiles.Failure.refusingToOverwriteUserFile {
            throw SwiftVaporGeneratedTextFileError.refusingToOverwriteUserFile(relativePath)
        }
    }
}
