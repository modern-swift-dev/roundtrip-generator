import GeneratorBuilder
import SwiftSyntax
import SwiftSyntaxBuilder

/// Generates the JSON value that the `garbage` case of a dynamic object keeps its payload in.
struct JSONValueSupportGenerator {
    static let fileName = "\(SwiftJSONValue.typeName).generated.swift"

    func write(to directory: SwiftOutputDirectory) {
        let source = SourceFileSyntax {
            SwiftImport(name: "Foundation").declaration
            SwiftJSONValue.declaration.with(\.leadingTrivia, .newlines(2) + SwiftJSONValue.declaration.leadingTrivia)
        }
        directory.add(SwiftSyntaxNode(source), named: Self.fileName)
    }
}
