// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public struct ShowcaseWebSocketsChatRejection: Codable, Sendable {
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
