// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public struct ShowcaseWebSocketsChatReceipt: Codable, Sendable {
    public var requestId: String
    public var messageId: String
    public init(requestId: String, messageId: String) {
        self.requestId = requestId
        self.messageId = messageId
    }
    public enum CodingKeys: String, CodingKey {
        case requestId = "request_id"
        case messageId = "message_id"
    }
}
