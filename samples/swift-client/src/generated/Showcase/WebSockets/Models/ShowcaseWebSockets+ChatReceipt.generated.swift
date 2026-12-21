import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
// ☠️☠️☠️ This is generated code, modify at your own risk
public extension ShowcaseWebSocketsApi {
    struct ChatReceipt: Codable, Sendable {
        public var requestId: String
        public var messageId: String
        public init(requestId: String, messageId: String) {
            self.requestId = requestId
            self.messageId = messageId
        }
        public enum CodingKeys: String, CodingKey {
            case requestId = "request_id"
            case messageId = "message_id"
        }
    }
}