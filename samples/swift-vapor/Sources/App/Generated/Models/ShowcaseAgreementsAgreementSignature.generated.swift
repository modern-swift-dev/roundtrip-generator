// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public enum ShowcaseAgreementsAgreementSignature: Codable, Sendable {
    /// An object of a type this version does not know, with its full JSON.
    case garbage(GeneratedJSONValue)
    case digital(Bool, Bool?, ShowcaseAgreementsAgreementClause)
        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            let contentType = try container.decode(ObjectType.self, forKey: .contentType)
            switch contentType {
            case .garbage:
                self = try .garbage(GeneratedJSONValue(from: decoder))
            case .digital:
                let legal = try container.decode(Bool.self, forKey: .legal, fixedValue: true)
                let expired = try container.decodeIfPresent(Bool.self, forKey: .expired, fixedValue: false)
                self = .digital(legal, expired, try Self.decodeCustomType(container))
            }
        }
        public func encode(to encoder: Encoder) throws {
            switch self {
            case let .garbage(value):
                try value.encode(to: encoder)
            case let .digital(legal, expired, value):
                    var container = encoder.container(keyedBy: CodingKeys.self)
                    try container.encode(objectType, forKey: .contentType)
                    try container.encode(legal, forKey: .legal)
                    try container.encodeIfPresent(expired, forKey: .expired)
                    try container.encode(value, forKey: .extras)
            }
        }
        private static func decodeCustomType<T: Decodable>(_ container: KeyedDecodingContainer<CodingKeys>) throws -> T {
            if let value = try container.decodeIfPresent(T.self, forKey: .extras) {
                return value
            }

            if let value = try container.decodeIfPresent(T.self, forKey: .extra) {
                return value
            }

        throw DecodingError.dataCorrupted(
            DecodingError.Context(codingPath: container.codingPath, debugDescription: "Missing object data")
        )
    }
    public enum CodingKeys: String, CodingKey {
        case contentType = "kind"
        case extras = "clause"
        case extra = "extra"
        case legal = "legal"
        case expired = "expired"
    }
    public enum ObjectType: String, Codable, Sendable, CaseIterable, Identifiable {
        case garbage = "__garbage__"
        case digital
        public var id: String {
            rawValue
        }
        public init(from decoder: Decoder) throws {
            let container = try decoder.singleValueContainer()
            let value = try container.decode(String.self)
            self = Self(rawValue: value) ?? .garbage
        }
    }
        public var objectType: ObjectType {
            switch self {
            case .garbage:
                return .garbage
            case .digital:
                return .digital
            }
        }
}
