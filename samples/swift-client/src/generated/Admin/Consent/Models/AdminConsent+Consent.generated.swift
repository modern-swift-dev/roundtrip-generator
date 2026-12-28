// ☠️☠️☠️ This is generated code, modify at your own risk
import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
public extension AdminConsentApi {
    struct Consent: Codable, Sendable, Hashable {
        public var email: String
        public var accepted: Bool
        public var nickname: String?
        public var comment: String?
        public init(email: String, accepted: Bool = true, nickname: String? = nil, comment: String? = nil) {
            self.email = email
            self.accepted = accepted
            self.nickname = nickname
            self.comment = comment
        }
        public enum CodingKeys: String, CodingKey {
            case email
            case accepted
            case nickname
            case comment
        }
    }
}