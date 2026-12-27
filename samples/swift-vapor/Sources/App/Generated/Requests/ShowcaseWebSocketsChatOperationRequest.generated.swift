// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public struct ShowcaseWebSocketsChatOperationRequest: Sendable {
    public var roomId: String
    public var nickname: String?
    public var clientVersion: String?
    public var apiKey: String
    public init(roomId: String, nickname: String?, clientVersion: String?, apiKey: String) {
        self.roomId = roomId
        self.nickname = nickname
        self.clientVersion = clientVersion
        self.apiKey = apiKey
    }
}
