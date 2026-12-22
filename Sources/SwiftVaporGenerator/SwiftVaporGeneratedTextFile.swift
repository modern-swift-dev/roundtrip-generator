import Foundation
import GeneratorBuilder
import SwiftBasicFormat
import SwiftSyntax

public enum SwiftVaporGeneratedTextFileError: Error, Equatable, LocalizedError {
    case invalidRelativePath(String)
    case refusingToOverwriteUserFile(String)

    public var errorDescription: String? {
        switch self {
            case let .invalidRelativePath(path):
                "Invalid generated Swift Vapor file path: \(path)"
            case let .refusingToOverwriteUserFile(path):
                "Refusing to overwrite user-owned Swift Vapor file: \(path)"
        }
    }
}

public struct SwiftVaporGeneratedTextFile: Sendable, Equatable {
    public static let managedHeader = "// Generated code. Do not edit."
    public static let managedCommentHeader = "# Generated code. Do not edit."

    public let relativePath: String
    public let contents: String

    public init(relativePath: String, contents: String) {
        self.relativePath = relativePath
        self.contents = GeneratedFiles.normalized(contents)
    }

    init(relativePath: String, syntax: SourceFileSyntax) {
        precondition(!syntax.hasError, "Invalid generated Swift syntax in \(relativePath)")
        self.init(relativePath: relativePath, contents: syntax.formatted().description)
    }

    public func write(to directoryURL: URL) throws {
        try write(to: directoryURL, overwritePolicy: .replaceManagedFiles)
    }

    public func write(to directoryURL: URL, overwritePolicy: SwiftVaporGeneratedFileOverwritePolicy) throws {
        do {
            try GeneratedFiles.write(
                contents,
                to: relativePath,
                in: directoryURL,
                replacesGeneratedFiles: overwritePolicy == .replaceManagedFiles,
            )
        } catch GeneratedFiles.Failure.invalidRelativePath {
            throw SwiftVaporGeneratedTextFileError.invalidRelativePath(relativePath)
        } catch GeneratedFiles.Failure.refusingToOverwriteUserFile {
            throw SwiftVaporGeneratedTextFileError.refusingToOverwriteUserFile(relativePath)
        }
    }
}
