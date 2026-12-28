// ☠️☠️☠️ This is generated code, modify at your own risk
import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
public extension AdminConsentApi {
    struct IdentifiedConsent: Codable, Sendable, Hashable, Identifiable {
        public var consentKey: String
        public var email: String
        public var accepted: Bool
        public var nickname: String?
        public var comment: String?
        public var id: String {
            self.consentKey
        }
        public init(consentKey: String, email: String, accepted: Bool = true, nickname: String? = nil, comment: String? = nil) {
            self.consentKey = consentKey
            self.email = email
            self.accepted = accepted
            self.nickname = nickname
            self.comment = comment
        }
        public enum CodingKeys: String, CodingKey {
            case consentKey = "consent_key"
            case email
            case accepted
            case nickname
            case comment
        }
    }
}