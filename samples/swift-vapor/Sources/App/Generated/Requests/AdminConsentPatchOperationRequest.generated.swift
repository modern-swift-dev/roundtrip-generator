// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public struct AdminConsentPatchOperationRequest: Sendable {
    public var consentId: String
    public var body: AdminConsentPatchedConsent
    public init(consentId: String, body: AdminConsentPatchedConsent) {
        self.consentId = consentId
        self.body = body
    }
}
