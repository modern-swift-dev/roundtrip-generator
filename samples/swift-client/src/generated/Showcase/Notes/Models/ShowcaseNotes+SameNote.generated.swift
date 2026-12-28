// ☠️☠️☠️ This is generated code, modify at your own risk
import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
public extension ShowcaseNotesApi {
    enum SameNote: Codable, Sendable {
        case text(String, NoteText)
        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            let contentType = try container.decode(ObjectType.self, forKey: .contentType)
            switch contentType {
            case .text:
                let author = try container.decode(String.self, forKey: .author)
                    self = .text(author, try SameNote.decodeCustomType(container))
            }
        }
        /// Encoder to JSON
        public func encode(to encoder: Encoder) throws {
            switch self {
            case let .text(author, value):
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(objectType, forKey: .contentType)
            try container.encode(author, forKey: .author)
            try container.encode(value, forKey: .extras)
            }
        }
        /// Utility method that allows to decode from `extras`
        private static func decodeCustomType<T: Decodable>(_ container: KeyedDecodingContainer<CodingKeys>) throws -> T {
            if let value = try container.decodeIfPresent(T.self, forKey: .extras) {
                return value
            }

            throw DecodingError.dataCorrupted(
                DecodingError.Context(codingPath: container.codingPath, debugDescription: "Missing object data")
            )
        }
        /// The coding keys
        public enum CodingKeys: String, CodingKey {
            case contentType = "kind"
            case extras = "data"
            case author = "author"
        }
        /// The list of supported object types
public enum ObjectType: String, Codable, CaseIterable, Sendable, Identifiable {
            case text
            public var id: String {
                rawValue
            }
        }
        public var objectType: ObjectType {
            switch self {
            case .text:
                return .text
            }
        }
    }
}