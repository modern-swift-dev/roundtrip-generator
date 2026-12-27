import Foundation
import GeneratorBuilder
import GeneratorModels
import SwiftSyntax
import SwiftSyntaxBuilder

/// Generates how requests get their headers, and the error for a value that servers would not all read as it was sent.
struct HeaderValueSupportGenerator {
    let imports: [ApiImport]

    static let fileName = "HeaderValues.generated.swift"

    func write(to url: URL) throws {
        let source = SourceFileSyntax {
            for value in imports.swiftUniqueImports {
                SwiftImport(name: value.name, annotation: value.annotation).declaration
            }

            SwiftGeneratedSyntax.parse("invalid header value error") {
                try StructDeclSyntax(
                    """
                    // ☠️☠️☠️ This is generated code, modify at your own risk
                    /// A header value that is not printable ASCII, which servers would not all read as it was sent.
                    public struct InvalidHeaderValueError: LocalizedError {
                        /// The name of the header.
                        public let name: String

                        public var errorDescription: String? {
                            "The value of the header \\(name) is not printable ASCII."
                        }
                    }
                    """,
                )
            }

            SwiftGeneratedSyntax.parse("request headers extension") {
                try ExtensionDeclSyntax(
                    """
                    extension URLRequest {
                        /// Throws `InvalidHeaderValueError` for a value with characters other than printable ASCII and tabs.
                        mutating func addHeaders(_ headers: [String: String]) throws {
                            for (name, value) in headers {
                                guard value.utf8.allSatisfy({ $0 == 0x09 || (0x20 ... 0x7E).contains($0) }) else {
                                    throw InvalidHeaderValueError(name: name)
                                }
                                addHeader(value, name: name)
                            }
                        }
                    }
                    """,
                )
            }
        }
        try SwiftSyntaxNode(source).write(to: url.appendingPathComponent(Self.fileName))
    }
}
