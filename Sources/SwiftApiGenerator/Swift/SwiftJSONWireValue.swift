import SwiftSyntax
import SwiftSyntaxBuilder

/// The wrapper that generated Swift clients and Vapor servers encode every JSON value with.
///
/// `JSONEncoder` writes UUIDs in upper case and its `.iso8601` dates in whole seconds. The wrapper
/// passes every value the encoder reaches, so it also covers generic and hand-written types.
package enum SwiftJSONWireValue {
    package static func declarations(typeName: String) -> [DeclSyntax] {
        [
            DeclSyntax(wireValue(typeName: typeName)),
            DeclSyntax(stringKeyedDictionary(typeName: typeName)),
            DeclSyntax(dictionaryConformance(typeName: typeName)),
            DeclSyntax(wireEncoder(typeName: typeName))
        ]
    }

    private static func wireValue(typeName: String) -> StructDeclSyntax {
        SwiftGeneratedSyntax.parse("JSON wire value") {
            try StructDeclSyntax(
                """
                /// A value written as every generated target writes JSON: UUIDs in lower case, and dates with milliseconds.
                struct \(raw: typeName): Encodable {
                    private let value: any Encodable
                    private let writesMilliseconds: Bool

                    /// - parameter encoder: The encoder that writes the value. Dates get milliseconds when its strategy is
                    ///   `.iso8601`, which drops them. Any other strategy is kept.
                    init(_ value: some Encodable, encoder: JSONEncoder?) {
                        let writesMilliseconds = if case .iso8601 = encoder?.dateEncodingStrategy {
                            true
                        } else {
                            false
                        }
                        self.init(value, writesMilliseconds: writesMilliseconds)
                    }

                    fileprivate init(_ value: some Encodable, writesMilliseconds: Bool) {
                        self.value = value
                        self.writesMilliseconds = writesMilliseconds
                    }

                    func encode(to encoder: any Encoder) throws {
                        switch value {
                            case let uuid as UUID:
                                try uuid.uuidString.lowercased().encode(to: encoder)
                            case let date as Date where writesMilliseconds:
                                try Self.text(of: date).encode(to: encoder)
                            case is String, is Bool, is any BinaryInteger, is any BinaryFloatingPoint, is Date, is Data, is URL, is Decimal:
                                // The encoder has its own form for these types, and applies it in a container only.
                                var container = encoder.singleValueContainer()
                                try container.encode(value)
                            case let dictionary as any \(raw: typeName)StringKeyedDictionary:
                                // The encoder leaves the keys of a dictionary as they are, but converts the keys of a type.
                                var container = encoder.singleValueContainer()
                                try container.encode(dictionary.wireValues(writesMilliseconds: writesMilliseconds))
                            default:
                                try value.encode(to: \(raw: typeName)Encoder(base: encoder, writesMilliseconds: writesMilliseconds))
                        }
                    }

                    /// The date in ISO 8601 form in GMT with milliseconds, such as `2025-01-31T14:30:00.250Z`.
                    private static func text(of date: Date) throws -> String {
                        // Rounded first: formatting a `Double` can turn `.123` into `.122`.
                        guard let milliseconds = Int64(exactly: (date.timeIntervalSince1970 * 1000).rounded()) else {
                            throw EncodingError.invalidValue(date, .init(codingPath: [], debugDescription: "The date is not finite"))
                        }
                        let fraction = (milliseconds % 1000 + 1000) % 1000
                        let wholeSeconds = Date(timeIntervalSince1970: TimeInterval((milliseconds - fraction) / 1000))
                        let text = Date.ISO8601FormatStyle().format(wholeSeconds)
                        return "\\(text.dropLast()).\\(String(1000 + fraction).dropFirst())Z"
                    }
                }
                """,
            )
        }
    }

    private static func stringKeyedDictionary(typeName: String) -> ProtocolDeclSyntax {
        SwiftGeneratedSyntax.parse("JSON wire value dictionary") {
            try ProtocolDeclSyntax(
                """
                private protocol \(raw: typeName)StringKeyedDictionary {
                    func wireValues(writesMilliseconds: Bool) -> [String: \(raw: typeName)]
                }
                """,
            )
        }
    }

    private static func dictionaryConformance(typeName: String) -> ExtensionDeclSyntax {
        SwiftGeneratedSyntax.parse("JSON wire value dictionary conformance") {
            try ExtensionDeclSyntax(
                """
                extension Dictionary: \(raw: typeName)StringKeyedDictionary where Key == String, Value: Encodable {
                    fileprivate func wireValues(writesMilliseconds: Bool) -> [String: \(raw: typeName)] {
                        mapValues { \(raw: typeName)($0, writesMilliseconds: writesMilliseconds) }
                    }
                }
                """,
            )
        }
    }

    private static func wireEncoder(typeName: String) -> StructDeclSyntax {
        SwiftGeneratedSyntax.parse("JSON wire value encoder") {
            try StructDeclSyntax(
                """
                /// Wraps every value that a type encodes, primitives included, in `\(raw: typeName)`.
                private struct \(raw: typeName)Encoder: Encoder {
                    let base: any Encoder
                    let writesMilliseconds: Bool

                    var codingPath: [any CodingKey] {
                        base.codingPath
                    }

                    var userInfo: [CodingUserInfoKey: Any] {
                        base.userInfo
                    }

                    func container<Key: CodingKey>(keyedBy type: Key.Type) -> KeyedEncodingContainer<Key> {
                        KeyedEncodingContainer(Keyed(base: base.container(keyedBy: type), writesMilliseconds: writesMilliseconds))
                    }

                    func unkeyedContainer() -> any UnkeyedEncodingContainer {
                        Unkeyed(base: base.unkeyedContainer(), writesMilliseconds: writesMilliseconds)
                    }

                    func singleValueContainer() -> any SingleValueEncodingContainer {
                        SingleValue(base: base.singleValueContainer(), writesMilliseconds: writesMilliseconds)
                    }

                    private struct Keyed<Key: CodingKey>: KeyedEncodingContainerProtocol {
                        var base: KeyedEncodingContainer<Key>
                        let writesMilliseconds: Bool

                        var codingPath: [any CodingKey] {
                            base.codingPath
                        }

                        mutating func encodeNil(forKey key: Key) throws {
                            try base.encodeNil(forKey: key)
                        }

                        mutating func encode(_ value: some Encodable, forKey key: Key) throws {
                            try base.encode(\(raw: typeName)(value, writesMilliseconds: writesMilliseconds), forKey: key)
                        }

                        mutating func nestedContainer<NestedKey: CodingKey>(keyedBy type: NestedKey.Type, forKey key: Key) -> KeyedEncodingContainer<NestedKey> {
                            KeyedEncodingContainer(Keyed<NestedKey>(base: base.nestedContainer(keyedBy: type, forKey: key), writesMilliseconds: writesMilliseconds))
                        }

                        mutating func nestedUnkeyedContainer(forKey key: Key) -> any UnkeyedEncodingContainer {
                            Unkeyed(base: base.nestedUnkeyedContainer(forKey: key), writesMilliseconds: writesMilliseconds)
                        }

                        mutating func superEncoder() -> any Encoder {
                            \(raw: typeName)Encoder(base: base.superEncoder(), writesMilliseconds: writesMilliseconds)
                        }

                        mutating func superEncoder(forKey key: Key) -> any Encoder {
                            \(raw: typeName)Encoder(base: base.superEncoder(forKey: key), writesMilliseconds: writesMilliseconds)
                        }
                    }

                    private struct Unkeyed: UnkeyedEncodingContainer {
                        var base: any UnkeyedEncodingContainer
                        let writesMilliseconds: Bool

                        var codingPath: [any CodingKey] {
                            base.codingPath
                        }

                        var count: Int {
                            base.count
                        }

                        mutating func encodeNil() throws {
                            try base.encodeNil()
                        }

                        mutating func encode(_ value: some Encodable) throws {
                            try base.encode(\(raw: typeName)(value, writesMilliseconds: writesMilliseconds))
                        }

                        mutating func nestedContainer<NestedKey: CodingKey>(keyedBy type: NestedKey.Type) -> KeyedEncodingContainer<NestedKey> {
                            KeyedEncodingContainer(Keyed(base: base.nestedContainer(keyedBy: type), writesMilliseconds: writesMilliseconds))
                        }

                        mutating func nestedUnkeyedContainer() -> any UnkeyedEncodingContainer {
                            Unkeyed(base: base.nestedUnkeyedContainer(), writesMilliseconds: writesMilliseconds)
                        }

                        mutating func superEncoder() -> any Encoder {
                            \(raw: typeName)Encoder(base: base.superEncoder(), writesMilliseconds: writesMilliseconds)
                        }
                    }

                    private struct SingleValue: SingleValueEncodingContainer {
                        var base: any SingleValueEncodingContainer
                        let writesMilliseconds: Bool

                        var codingPath: [any CodingKey] {
                            base.codingPath
                        }

                        mutating func encodeNil() throws {
                            try base.encodeNil()
                        }

                        mutating func encode(_ value: some Encodable) throws {
                            try base.encode(\(raw: typeName)(value, writesMilliseconds: writesMilliseconds))
                        }
                    }
                }
                """,
            )
        }
    }
}
