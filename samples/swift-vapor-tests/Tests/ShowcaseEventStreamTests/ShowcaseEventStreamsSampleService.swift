import App
import Foundation
import Vapor

/// Sample handlers for the showcase event-stream operations.
struct ShowcaseEventStreamsSampleService: ShowcaseEventStreamsService {
    typealias NotificationMessage = StreamMessage<ShowcaseEventStreamsWatchNotificationsOperationEvent>

    /// Called with the operation name when the client cancelled one of its event sequences.
    let onCancel: @Sendable (String) -> Void

    static let notifications: [NotificationMessage] = [
        NotificationMessage(
            .notification(.push(.public, nil, ShowcaseSampleModelsPushNotification(
                id: UUID(),
                title: "Build finished",
                body: "All green",
                customData: [:],
            ))),
            id: "1",
        ),
        NotificationMessage(.heartbeat, id: "2")
    ]

    /// Sends the notifications after `lastEventId`, then stays open like a live feed.
    func watchNotifications(
        _ request: ShowcaseEventStreamsWatchNotificationsOperationRequest,
    ) async throws -> GeneratedResponse<AsyncThrowingStream<NotificationMessage, any Error>> {
        guard request.channel != "unknown" else {
            throw Abort(.notFound, reason: "Unknown channel")
        }
        let start = request.lastEventId
            .flatMap { id in Self.notifications.firstIndex { $0.id == id } }
            .map { $0 + 1 } ?? 0
        let (stream, continuation) = AsyncThrowingStream.makeStream(of: NotificationMessage.self)
        continuation.onTermination = { termination in
            if case .cancelled = termination {
                onCancel("watchNotifications")
            }
        }
        for message in Self.notifications[start...] {
            continuation.yield(message)
        }
        return GeneratedResponse(value: stream)
    }

    /// Streams a report for `query`. The queries `invalid`, `fail` and `status` misbehave on purpose.
    func generateReport(
        _ request: ShowcaseEventStreamsGenerateReportOperationRequest,
    ) async throws -> GeneratedResponse<AsyncThrowingStream<ShowcaseEventStreamsGenerateReportOperationEvent, any Error>> {
        let query = request.body.query
        let (stream, continuation) = AsyncThrowingStream.makeStream(of: ShowcaseEventStreamsGenerateReportOperationEvent.self)
        guard query != "status" else {
            continuation.finish()
            return GeneratedResponse(status: .accepted, value: stream)
        }
        continuation.yield(.progress(ShowcaseEventStreamsReportProgress(percent: 50)))
        switch query {
            case "invalid":
                // JSON cannot encode NaN, so this event fails validation.
                continuation.yield(.progress(ShowcaseEventStreamsReportProgress(percent: .nan)))
                continuation.finish()
            case "fail":
                continuation.finish(throwing: Abort(.internalServerError, reason: "Report failed"))
            default:
                continuation.yield(.rowReady(ShowcaseEventStreamsReportRow(index: 0, value: query)))
                continuation.yield(.completed(ShowcaseEventStreamsReportSummary(rowCount: 1, completedAt: Date(timeIntervalSince1970: 0))))
                continuation.finish()
        }
        return GeneratedResponse(value: stream)
    }
}

/// Accepts only `Authorization: Bearer sample` on secured operations.
struct SampleSecurityMiddleware: GeneratedSecurityMiddleware {
    func requireAuthorization(_ request: GeneratedSecurityRequest) async throws {
        guard request.headers["authorization"] == "Bearer sample" else {
            throw Abort(.unauthorized)
        }
    }

    func authorizeOptional(_: GeneratedSecurityRequest) async throws {}
}
