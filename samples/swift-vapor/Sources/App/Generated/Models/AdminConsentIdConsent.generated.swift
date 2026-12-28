// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public struct AdminConsentIdConsent: Codable, Sendable {
    public var consentKey: String
    public init(consentKey: String) {
        self.consentKey = consentKey
    }
    public enum CodingKeys: String, CodingKey {
        case consentKey = "consent_key"
    }
}
