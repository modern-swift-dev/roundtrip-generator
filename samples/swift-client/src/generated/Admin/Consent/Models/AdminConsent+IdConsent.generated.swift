// ☠️☠️☠️ This is generated code, modify at your own risk
import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
public extension AdminConsentApi {
    struct IdConsent: Codable, Sendable {
        public var consentKey: String
        public init(consentKey: String) {
            self.consentKey = consentKey
        }
        public enum CodingKeys: String, CodingKey {
            case consentKey = "consent_key"
        }
    }
}