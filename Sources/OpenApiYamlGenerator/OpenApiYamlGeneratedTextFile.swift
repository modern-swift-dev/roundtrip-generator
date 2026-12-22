import Foundation
import GeneratorBuilder

public enum OpenApiYamlGeneratedFileOverwritePolicy: Sendable, Equatable {
    case neverOverwriteExisting
    case replaceManagedFiles
}

public enum OpenApiYamlGeneratedTextFileError: Error, Equatable, LocalizedError {
    case invalidRelativePath(String)
    case refusingToOverwriteUserFile(String)

    public var errorDescription: String? {
        switch self {
            case let .invalidRelativePath(path):
                "Invalid generated OpenAPI YAML file path: \(path)"
            case let .refusingToOverwriteUserFile(path):
                "Refusing to overwrite user-owned OpenAPI YAML file: \(path)"
        }
    }
}

public struct OpenApiYamlGeneratedTextFile: Sendable, Equatable {
    public static let managedHeader = "# Generated code. Do not edit."

    public let relativePath: String
    public let contents: String

    public init(relativePath: String, contents: String) {
        self.relativePath = relativePath
        self.contents = GeneratedFiles.normalized(contents)
    }

    public func write(to directoryURL: URL) throws {
        try write(to: directoryURL, overwritePolicy: .replaceManagedFiles)
    }

    public func write(to directoryURL: URL, overwritePolicy: OpenApiYamlGeneratedFileOverwritePolicy) throws {
        do {
            try GeneratedFiles.write(
                contents,
                to: relativePath,
                in: directoryURL,
                replacesGeneratedFiles: overwritePolicy == .replaceManagedFiles,
            )
        } catch GeneratedFiles.Failure.invalidRelativePath {
            throw OpenApiYamlGeneratedTextFileError.invalidRelativePath(relativePath)
        } catch GeneratedFiles.Failure.refusingToOverwriteUserFile {
            throw OpenApiYamlGeneratedTextFileError.refusingToOverwriteUserFile(relativePath)
        }
    }
}
