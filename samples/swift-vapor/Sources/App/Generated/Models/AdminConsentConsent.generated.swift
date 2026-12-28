// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public struct AdminConsentConsent: Codable, Sendable, Hashable {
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
}
