// Generated code. Do not edit.
import Foundation
import Vapor

public protocol ShowcaseEventStreamsService: Sendable {
    func watchNotifications(_ request: ShowcaseEventStreamsWatchNotificationsOperationRequest) async throws -> GeneratedResponse<AsyncThrowingStream<
        StreamMessage<ShowcaseEventStreamsWatchNotificationsOperationEvent>,
        any Error
    >>
    func generateReport(_ request: ShowcaseEventStreamsGenerateReportOperationRequest) async throws -> GeneratedResponse<AsyncThrowingStream<
        ShowcaseEventStreamsGenerateReportOperationEvent,
        any Error
    >>
}

public struct NotImplementedShowcaseEventStreamsService: ShowcaseEventStreamsService {
    public init() {}

    public func watchNotifications(_: ShowcaseEventStreamsWatchNotificationsOperationRequest) async throws -> GeneratedResponse<AsyncThrowingStream<
        StreamMessage<ShowcaseEventStreamsWatchNotificationsOperationEvent>,
        any Error
    >> {
        throw Abort(.notImplemented)
    }

    public func generateReport(_: ShowcaseEventStreamsGenerateReportOperationRequest) async throws -> GeneratedResponse<AsyncThrowingStream<
        ShowcaseEventStreamsGenerateReportOperationEvent,
        any Error
    >> {
        throw Abort(.notImplemented)
    }
}
