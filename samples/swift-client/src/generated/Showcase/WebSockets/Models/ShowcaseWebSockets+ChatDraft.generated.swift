import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
// ☠️☠️☠️ This is generated code, modify at your own risk
public extension ShowcaseWebSocketsApi {
    struct ChatDraft: Codable, Sendable {
        public var requestId: String
        public var text: String
        public init(requestId: String, text: String) {
            self.requestId = requestId
            self.text = text
        }
        public enum CodingKeys: String, CodingKey {
            case requestId = "request_id"
            case text
        }
    }
}