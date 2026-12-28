// ☠️☠️☠️ This is generated code, modify at your own risk
import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
public extension ShowcaseApi {
    enum NotificationEnvelope: Codable, Sendable, Identifiable, Equatable, Hashable {
        /// An object of a type this version does not know, with its full JSON.
        case garbage(GeneratedJSONValue)
        case email(SampleVisibility, Date?, EmailNotification)
        case push(SampleVisibility, Date?, PushNotification)
        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            let contentType = try ObjectType(rawValue: container.decode(String.self, forKey: .contentType)) ?? .garbage
            switch contentType {
            case .garbage:
                self = try .garbage(GeneratedJSONValue(from: decoder))
            case .email:
                let visibility = try container.decode(SampleVisibility.self, forKey: .visibility)
                let sentAt = try container.decodeIfPresent(Date.self, forKey: .sentAt)
                    self = .email(visibility, sentAt, try NotificationEnvelope.decodeCustomType(container))
            case .push:
                let visibility = try container.decode(SampleVisibility.self, forKey: .visibility)
                let sentAt = try container.decodeIfPresent(Date.self, forKey: .sentAt)
                    self = .push(visibility, sentAt, try NotificationEnvelope.decodeCustomType(container))
            }
        }
        /// Encoder to JSON
        public func encode(to encoder: Encoder) throws {
            switch self {
            case let .garbage(value):
                try value.encode(to: encoder)
            case let .email(visibility, sentAt, value):
                var container = encoder.container(keyedBy: CodingKeys.self)
                try container.encode(objectType, forKey: .contentType)
            try container.encode(visibility, forKey: .visibility)
            try container.encodeIfPresent(sentAt, forKey: .sentAt)
                try container.encode(value, forKey: .extras)
            case let .push(visibility, sentAt, value):
                var container = encoder.container(keyedBy: CodingKeys.self)
                try container.encode(objectType, forKey: .contentType)
            try container.encode(visibility, forKey: .visibility)
            try container.encodeIfPresent(sentAt, forKey: .sentAt)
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
            case contentType = "channel"
            case extras = "payload"
            case extra = "data"
            case visibility = "visibility"
            case sentAt = "sent_at"
        }
        /// The list of supported object types
public enum ObjectType: String, Codable, CaseIterable, Sendable, Identifiable {
            case garbage = "__garbage__"
            case email
            case push
            public var id: String {
                rawValue
            }
        }
        public var objectType: ObjectType {
            switch self {
            case .garbage:
                return .garbage
            case .email:
                return .email
            case .push:
                return .push
            }
        }
        public var id: String {
            switch self {
            case .garbage:
                return ObjectType.garbage.rawValue
            case let .email(_, _, value):
                return "\(ObjectType.email.rawValue)_\(value.id)"
            case let .push(_, _, value):
                return "\(ObjectType.push.rawValue)_\(value.id)"
            }
        }
    }
}