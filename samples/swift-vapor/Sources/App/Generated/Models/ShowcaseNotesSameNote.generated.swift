// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public enum ShowcaseNotesSameNote: Codable, Sendable {
    case text(String, ShowcaseNotesNoteText)
        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            let contentType = try container.decode(ObjectType.self, forKey: .contentType)
            switch contentType {
            case .text:
                let author = try container.decode(String.self, forKey: .author)
                self = .text(author, try Self.decodeCustomType(container))
            }
        }
        public func encode(to encoder: Encoder) throws {
            switch self {
            case let .text(author, value):
                    var container = encoder.container(keyedBy: CodingKeys.self)
                    try container.encode(objectType, forKey: .contentType)
                    try container.encode(author, forKey: .author)
                    try container.encode(value, forKey: .extras)
            }
        }
        private static func decodeCustomType<T: Decodable>(_ container: KeyedDecodingContainer<CodingKeys>) throws -> T {
            if let value = try container.decodeIfPresent(T.self, forKey: .extras) {
                return value
            }

        throw DecodingError.dataCorrupted(
            DecodingError.Context(codingPath: container.codingPath, debugDescription: "Missing object data")
        )
    }
    public enum CodingKeys: String, CodingKey {
        case contentType = "kind"
        case extras = "data"
        case author = "author"
    }
    public enum ObjectType: String, Codable, Sendable, CaseIterable, Identifiable {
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
