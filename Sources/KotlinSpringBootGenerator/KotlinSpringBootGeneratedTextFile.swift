import Foundation
import GeneratorBuilder

public enum KotlinSpringBootGeneratedTextFileError: Error, Equatable, LocalizedError {
    case invalidRelativePath(String)
    case refusingToOverwriteUserFile(String)

    public var errorDescription: String? {
        switch self {
            case let .invalidRelativePath(path):
                "Invalid generated Kotlin Spring Boot file path: \(path)"
            case let .refusingToOverwriteUserFile(path):
                "Refusing to overwrite user-owned Kotlin Spring Boot file: \(path)"
        }
    }
}

public struct KotlinSpringBootGeneratedTextFile: Sendable, Equatable {
    public static let managedHeader = "// Generated code. Do not edit."

    public let relativePath: String
    public let contents: String

    public init(relativePath: String, contents: String) {
        self.relativePath = relativePath
        self.contents = GeneratedFiles.normalized(contents)
    }

    public func write(
        to directoryURL: URL,
        overwritePolicy: KotlinSpringBootGeneratedFileOverwritePolicy = .replaceManagedFiles,
    ) throws {
        do {
            try GeneratedFiles.write(
                contents,
                to: relativePath,
                in: directoryURL,
                replacesGeneratedFiles: overwritePolicy == .replaceManagedFiles,
            )
        } catch GeneratedFiles.Failure.invalidRelativePath {
            throw KotlinSpringBootGeneratedTextFileError.invalidRelativePath(relativePath)
        } catch GeneratedFiles.Failure.refusingToOverwriteUserFile {
            throw KotlinSpringBootGeneratedTextFileError.refusingToOverwriteUserFile(relativePath)
        }
    }
}
