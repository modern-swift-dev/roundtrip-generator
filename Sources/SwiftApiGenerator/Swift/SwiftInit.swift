import Foundation
import GeneratorBuilder
import GeneratorModels
import SwiftBasicFormat
import SwiftSyntax
import SwiftSyntaxBuilder

struct SwiftInit: Codable, BodyNode {
    /// The Visibility modifier
    var visibility: SwiftVisibility

    /// The properties to assign in the init
    var properties: [SwiftProperty]

    init(
        visibility: SwiftVisibility,
        properties: [SwiftProperty],
    ) {
        self.visibility = visibility

        self.properties = properties.filter { !$0.isConstant }
    }

    var body: any Node {
        SwiftSyntaxNode(declaration)
    }

    var declaration: DeclSyntax {
        DeclSyntax(initializerDeclaration)
    }

    var initializerDeclaration: InitializerDeclSyntax {
        let parameters = properties
            .map { $0.initParameter.formatted().description }
            .joined(separator: ", ")

        let assignments = properties
            .map(\.name.swiftInitAssignment)
            .joined(separator: "\n")

        return SwiftGeneratedSyntax.parse("initializer") {
            if properties.isEmpty {
                try InitializerDeclSyntax("\(raw: visibility.rawValue) init() {}")
            } else {
                try InitializerDeclSyntax(
                    """
                    \(raw: visibility.rawValue) init(\(raw: parameters)) {
                    \(raw: assignments)
                    }
                    """,
                )
            }
        }
    }
}
