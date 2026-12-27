// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public struct ShowcaseEventStreamsWatchNotificationsOperationRequest: Sendable {
    public var channel: String?
    public var lastEventId: String?
    public init(channel: String?, lastEventId: String?) {
        self.channel = channel
        self.lastEventId = lastEventId
    }
}
