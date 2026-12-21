import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
// ☠️☠️☠️ This is generated code, modify at your own risk
public extension ShowcaseWebSocketsApi {
    struct ChatRejection: Codable, Sendable {
        public var requestId: String
        public var reason: String
        public init(requestId: String, reason: String) {
            self.requestId = requestId
            self.reason = reason
        }
        public enum CodingKeys: String, CodingKey {
            case requestId = "request_id"
            case reason
        }
    }
}