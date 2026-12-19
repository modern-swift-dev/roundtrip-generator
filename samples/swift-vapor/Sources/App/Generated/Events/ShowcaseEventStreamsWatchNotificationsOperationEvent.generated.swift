// Generated code. Do not edit.
import Foundation
import Vapor

public enum ShowcaseEventStreamsWatchNotificationsOperationEvent: Sendable {
    case notification(ShowcaseSampleModelsNotificationEnvelope)
    case heartbeat
}

extension ShowcaseEventStreamsWatchNotificationsOperationEvent: GeneratedServerSentEventConvertible {
    public func generatedServerSentEvent() throws -> GeneratedServerSentEvent {
        switch self {
            case let .notification(data):
                try GeneratedServerSentEvent(name: "notification", data: data)
            case .heartbeat:
                GeneratedServerSentEvent(name: "heartbeat")
        }
    }
}
