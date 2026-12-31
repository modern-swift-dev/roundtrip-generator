// ☠️☠️☠️ This is generated code, modify at your own risk
import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
public extension ShowcaseAgreementsApi {
    enum AgreementSignature: Codable, Sendable {
        /// An object of a type this version does not know, with its full JSON.
        case garbage(GeneratedJSONValue)
        case digital(Bool, Bool?, AgreementClause)
        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            let contentType = try ObjectType(rawValue: container.decode(String.self, forKey: .contentType)) ?? .garbage
            switch contentType {
            case .garbage:
                self = try .garbage(GeneratedJSONValue(from: decoder))
            case .digital:
                let legal = try container.decode(Bool.self, forKey: .legal)
                let expired = try container.decodeIfPresent(Bool.self, forKey: .expired)
                    self = .digital(legal, expired, try AgreementSignature.decodeCustomType(container))
            }
        }
        /// Encoder to JSON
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
        /// Utility method that allows to decode from `extras`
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
        /// The coding keys
        public enum CodingKeys: String, CodingKey {
            case contentType = "kind"
            case extras = "clause"
            case extra = "extra"
            case legal = "legal"
            case expired = "expired"
        }
        /// The list of supported object types
public enum ObjectType: String, Codable, CaseIterable, Sendable, Identifiable {
            case garbage = "__garbage__"
            case digital
            public var id: String {
                rawValue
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
}