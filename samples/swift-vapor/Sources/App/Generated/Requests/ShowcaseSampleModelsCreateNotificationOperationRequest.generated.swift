// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public struct ShowcaseSampleModelsCreateNotificationOperationRequest: Sendable {
    public var idempotencyKey: String?
    public var apiKey: String
    public var body: ShowcaseNotificationEnvelope
    public init(idempotencyKey: String?, apiKey: String, body: ShowcaseNotificationEnvelope) {
        self.idempotencyKey = idempotencyKey
        self.apiKey = apiKey
        self.body = body
    }
}
