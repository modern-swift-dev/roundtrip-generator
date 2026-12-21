import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
// ☠️☠️☠️ This is generated code, modify at your own risk
public extension ShowcaseWebSocketsApi {
    struct ChatMessage: Codable, Sendable {
        public var messageId: String
        public var author: String
        public var text: String
        public var sentAt: Date
        public init(messageId: String, author: String, text: String, sentAt: Date) {
            self.messageId = messageId
            self.author = author
            self.text = text
            self.sentAt = sentAt
        }
        public enum CodingKeys: String, CodingKey {
            case messageId = "message_id"
            case author
            case text
            case sentAt = "sent_at"
        }
    }
}