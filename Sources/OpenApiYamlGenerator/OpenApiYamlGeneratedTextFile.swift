import Foundation
import GeneratorBuilder

/// What writing does when the destination file already exists.
public enum OpenApiYamlGeneratedFileOverwritePolicy: Sendable, Equatable {
    /// Throws if the destination file exists, even a generated one.
    case neverOverwriteExisting
    /// Replaces a file that carries the generated-code marker and throws for any other existing file.
    case replaceManagedFiles
}

/// Errors thrown when a generated file can't be written.
public enum OpenApiYamlGeneratedTextFileError: Error, Equatable, LocalizedError {
    /// The path is empty, absolute, contains `..` or leads out of the output directory through a symbolic link.
    case invalidRelativePath(String)
    /// A file already exists at the path and the overwrite policy doesn't allow replacing it.
    case refusingToOverwriteUserFile(String)

    /// A message naming the file path.
    public var errorDescription: String? {
        switch self {
            case let .invalidRelativePath(path):
                "Invalid generated OpenAPI YAML file path: \(path)"
            case let .refusingToOverwriteUserFile(path):
                "Refusing to overwrite user-owned OpenAPI YAML file: \(path)"
        }
    }
}

/// A generated file: its path relative to the output directory and its text.
public struct OpenApiYamlGeneratedTextFile: Sendable, Equatable {
    /// The comment that marks a YAML file as generated.
    ///
    /// The initializer doesn't add it. A file written without a generated-code marker can't be replaced later.
    public static let managedHeader = "# Generated code. Do not edit."

    /// The path of the file relative to the output directory, separated by `/`.
    public let relativePath: String
    /// The file's text, normalized by the initializer.
    public let contents: String

    /// Creates a file, removing trailing whitespace from each line and ending the text with a single newline.
    public init(relativePath: String, contents: String) {
        self.relativePath = relativePath
        self.contents = GeneratedFiles.contents(contents, of: .openApi)
    }

    /// Writes the file under a directory, creating intermediate directories and replacing an existing generated file.
    ///
    /// - Parameter directoryURL: The output directory.
    /// - Throws: ``OpenApiYamlGeneratedTextFileError``, `GeneratedFileOwnershipError`, or a file system error.
    public func write(to directoryURL: URL) throws {
        try write(to: directoryURL, overwritePolicy: .replaceManagedFiles)
    }

    /// Writes the file under a directory, creating intermediate directories.
    ///
    /// - Parameters:
    ///   - directoryURL: The output directory.
    ///   - overwritePolicy: Whether an existing generated file may be replaced. Other existing files are never replaced.
    /// - Throws: ``OpenApiYamlGeneratedTextFileError``, `GeneratedFileOwnershipError`, or a file system error.
    public func write(to directoryURL: URL, overwritePolicy: OpenApiYamlGeneratedFileOverwritePolicy) throws {
        do {
            try GeneratedFiles.write(
                contents,
                to: relativePath,
                in: directoryURL,
                generator: .openApi,
                replacesGeneratedFiles: overwritePolicy == .replaceManagedFiles,
            )
        } catch GeneratedFiles.Failure.invalidRelativePath {
            throw OpenApiYamlGeneratedTextFileError.invalidRelativePath(relativePath)
        } catch GeneratedFiles.Failure.refusingToOverwriteUserFile {
            throw OpenApiYamlGeneratedTextFileError.refusingToOverwriteUserFile(relativePath)
        }
    }
}
