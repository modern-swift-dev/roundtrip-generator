import SwiftSyntax
import SwiftSyntaxBuilder

/// The JSON value that generated Swift clients and Vapor servers keep the payload of an unknown variant in.
package enum SwiftJSONValue {
    package static let typeName = "GeneratedJSONValue"

    package static var declaration: EnumDeclSyntax {
        SwiftGeneratedSyntax.parse("JSON value") {
            try EnumDeclSyntax(
                """
                /// Any JSON value.
                public enum \(raw: typeName): Codable, Sendable, Hashable {
                    case null
                    case bool(Bool)
                    case number(Decimal)
                    /// A number outside the range of `Decimal`, such as `1e200`.
                    case double(Double)
                    case string(String)
                    case array([\(raw: typeName)])
                    case object([String: \(raw: typeName)])

                    public init(from decoder: Decoder) throws {
                        let container = try decoder.singleValueContainer()
                        if container.decodeNil() {
                            self = .null
                        } else if let value = try? container.decode(Bool.self) {
                            self = .bool(value)
                        } else if let value = try? container.decode(Decimal.self) {
                            self = .number(value)
                        } else if let value = try? container.decode(Double.self) {
                            self = .double(value)
                        } else if let value = try? container.decode(String.self) {
                            self = .string(value)
                        } else if let value = try? container.decode([\(raw: typeName)].self) {
                            self = .array(value)
                        } else {
                            self = .object(try container.decode([String: \(raw: typeName)].self))
                        }
                    }

                    public func encode(to encoder: Encoder) throws {
                        var container = encoder.singleValueContainer()
                        switch self {
                            case .null:
                                try container.encodeNil()
                            case let .bool(value):
                                try container.encode(value)
                            case let .number(value):
                                try container.encode(value)
                            case let .double(value):
                                try container.encode(value)
                            case let .string(value):
                                try container.encode(value)
                            case let .array(value):
                                try container.encode(value)
                            case let .object(value):
                                try container.encode(value)
                        }
                    }
                }
                """,
            )
        }
    }
}
