// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public struct ShowcaseWebSocketsChatDraft: Codable, Sendable {
    public var requestId: String
    public var text: String
    public init(requestId: String, text: String) {
        self.requestId = requestId
        self.text = text
    }
    public enum CodingKeys: String, CodingKey {
        case requestId = "request_id"
        case text
    }
}
