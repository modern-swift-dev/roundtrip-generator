import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
// ☠️☠️☠️ This is generated code, modify at your own risk
public extension ShowcaseWebSocketsApi {
    struct ChatMember: Codable, Sendable {
        public var nickname: String
        public init(nickname: String) {
            self.nickname = nickname
        }
        public enum CodingKeys: String, CodingKey {
            case nickname
        }
    }
}