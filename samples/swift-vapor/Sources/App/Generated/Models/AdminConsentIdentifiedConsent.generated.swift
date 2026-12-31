// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public struct AdminConsentIdentifiedConsent: Codable, Sendable, Hashable, Identifiable {
    public var consentKey: String
    public var email: String
    public var accepted: Bool
    public var nickname: String?
    public var comment: String?
    public init(consentKey: String, email: String, accepted: Bool = true, nickname: String? = nil, comment: String? = nil) {
        self.consentKey = consentKey
        self.email = email
        self.accepted = accepted
        self.nickname = nickname
        self.comment = comment
    }
    public var id: String {
        self.consentKey
    }
    public enum CodingKeys: String, CodingKey {
        case consentKey = "consent_key"
        case email
        case accepted
        case nickname
        case comment
    }
    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.consentKey = try container.decode(String.self, forKey: .consentKey)
        self.email = try container.decode(String.self, forKey: .email)
        self.accepted = try container.decode(Bool.self, forKey: .accepted, fixedValue: true)
        self.nickname = try container.decodeIfPresent(String.self, forKey: .nickname)
        self.comment = try container.decodeIfPresent(String.self, forKey: .comment)
    }
}
