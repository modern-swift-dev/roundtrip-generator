import Foundation

/// A block node builder, which will add a new line between each sub-node
@resultBuilder public struct NodeBuilder {
    private static func makeNodeList(components: [any NodeConvertible]) -> any Node {
        NodeList(components.map { $0.asNode() })
    }

    /// Collects the statements of a builder body into a ``NodeList``, without adding separators.
    public static func buildBlock(_ components: any NodeConvertible...) -> any Node {
        makeNodeList(components: components)
    }

    /// Returns the node of a single statement without wrapping it in a list.
    public static func buildBlock(_ component: any NodeConvertible) -> any Node {
        component.asNode()
    }

    /// Supports `if` without `else`. A branch that is not taken contributes an empty ``NodeList``.
    public static func buildOptional(_ component: (any NodeConvertible)?) -> any Node {
        guard let component else {
            return NodeList([])
        }
        return component.asNode()
    }

    /// Supports the first branch of `if`-`else` and `switch`.
    public static func buildEither(first component: any NodeConvertible) -> any Node {
        component.asNode()
    }

    /// Supports the second branch of `if`-`else` and `switch`.
    public static func buildEither(second component: any NodeConvertible) -> any Node {
        component.asNode()
    }

    /// Supports `if #available`.
    public static func buildLimitedAvailability(_ component: any NodeConvertible) -> any Node {
        component.asNode()
    }

    /// Supports `for` loops, collecting every iteration into one ``NodeList``.
    public static func buildArray(_ components: [any Node]) -> any Node {
        makeNodeList(components: components)
    }

    /// Converts a ``NodeConvertible`` statement to its node.
    public static func buildExpression(_ expression: any NodeConvertible) -> any Node {
        expression.asNode()
    }

    /// Accepts a ``Node`` statement as is.
    public static func buildExpression(_ expression: any Node) -> any Node {
        expression
    }

    /// Returns the node built from the body.
    public static func buildFinalResult(_ component: any Node) -> any Node {
        component
    }

    /// Converts the built value to its node.
    public static func buildFinalResult(_ component: any NodeConvertible) -> any Node {
        component.asNode()
    }
}
