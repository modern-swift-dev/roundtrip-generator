import Foundation
import GeneratorBuilder
import GeneratorModels
import SwiftSyntax
import SwiftSyntaxBuilder

/// Generates `JSONWireValue`, which request bodies, channel messages and date parameters are encoded with.
struct JSONWireValueSupportGenerator {
    static let fileName = "JSONWireValue.generated.swift"

    func write(to directory: SwiftOutputDirectory) {
        let source = SourceFileSyntax {
            SwiftImport(name: "Foundation").declaration
            for declaration in SwiftJSONWireValue.declarations(typeName: "JSONWireValue") {
                declaration.with(\.leadingTrivia, .newlines(2) + declaration.leadingTrivia)
            }
        }
        directory.add(SwiftSyntaxNode(source), named: Self.fileName)
    }
}
