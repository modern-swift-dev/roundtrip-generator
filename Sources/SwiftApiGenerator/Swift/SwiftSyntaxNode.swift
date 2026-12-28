import GeneratorBuilder
import SwiftBasicFormat
import SwiftSyntax

struct SwiftSyntaxNode: Node {
    let syntax: any SyntaxProtocol

    init(_ syntax: any SyntaxProtocol) {
        self.syntax = syntax
    }

    func toString() -> String {
        SwiftTypeMark.strip(markedCode)
    }

    /// The code with marked type names, which ``SwiftNameResolution`` needs.
    var markedCode: String {
        syntax.formatted().description
    }
}
