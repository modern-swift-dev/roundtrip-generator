import Foundation
import GeneratorBuilder

public enum TypeScriptBackendGeneratedTextFileError: Error, Equatable, LocalizedError {
    case invalidRelativePath(String)
    case refusingToOverwriteUserFile(String)

    public var errorDescription: String? {
        switch self {
            case let .invalidRelativePath(path):
                "Invalid generated TypeScript backend file path: \(path)"
            case let .refusingToOverwriteUserFile(path):
                "Refusing to overwrite user-owned TypeScript backend file: \(path)"
        }
    }
}

public struct TypeScriptBackendGeneratedTextFile: Sendable, Equatable {
    public static let managedHeader = "// Generated code. Do not edit."
    public static let jsonManagedMarker = "\"x-generated\": \"Generated code. Do not edit.\""

    public let relativePath: String
    public let contents: String

    public init(relativePath: String, contents: String) {
        self.relativePath = relativePath
        self.contents = GeneratedFiles.normalized(contents)
    }

    public func write(to directoryURL: URL) throws {
        try write(to: directoryURL, overwritePolicy: .replaceManagedFiles)
    }

    public func write(to directoryURL: URL, overwritePolicy: TypeScriptBackendGeneratedFileOverwritePolicy) throws {
        do {
            try GeneratedFiles.write(
                contents,
                to: relativePath,
                in: directoryURL,
                replacesGeneratedFiles: overwritePolicy == .replaceManagedFiles,
            )
        } catch GeneratedFiles.Failure.invalidRelativePath {
            throw TypeScriptBackendGeneratedTextFileError.invalidRelativePath(relativePath)
        } catch GeneratedFiles.Failure.refusingToOverwriteUserFile {
            throw TypeScriptBackendGeneratedTextFileError.refusingToOverwriteUserFile(relativePath)
        }
    }

    public func validatedPathComponents() throws -> [String] {
        guard let components = GeneratedFiles.pathComponents(relativePath) else {
            throw TypeScriptBackendGeneratedTextFileError.invalidRelativePath(relativePath)
        }
        return components
    }
}
