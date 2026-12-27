import Foundation
import GeneratorBuilder
import GeneratorModels
import SwiftSyntax
import SwiftSyntaxBuilder

/// Generates `JSONWireValue`, which request bodies, channel messages and date parameters are encoded with.
struct JSONWireValueSupportGenerator {
    static let fileName = "JSONWireValue.generated.swift"

    func write(to url: URL) throws {
        let source = SourceFileSyntax {
            SwiftImport(name: "Foundation").declaration
            for declaration in SwiftJSONWireValue.declarations(typeName: "JSONWireValue") {
                declaration.with(\.leadingTrivia, .newlines(2) + declaration.leadingTrivia)
            }
        }
        .with(\.leadingTrivia, .lineComment("// ☠️☠️☠️ This is generated code, modify at your own risk") + .newline)
        try SwiftSyntaxNode(source).write(to: url.appendingPathComponent(Self.fileName))
    }
}
