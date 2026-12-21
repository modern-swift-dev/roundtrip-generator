import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST

// ☠️☠️☠️ This is generated code, modify at your own risk
// sourcery: AutoMockable
public protocol ShowcaseEventStreamsApiAsyncAwaitProtocol: Sendable {
    func watchNotifications(
        request: ShowcaseEventStreamsApi.WatchNotificationsOperation.Request
    ) async throws -> AsyncThrowingStream<StreamMessage<ShowcaseEventStreamsApi.WatchNotificationsOperation.Event>, any Error>
    func generateReport(
        request: ShowcaseEventStreamsApi.GenerateReportOperation.Request
    ) async throws -> AsyncThrowingStream<ShowcaseEventStreamsApi.GenerateReportOperation.Event, any Error>
}

// ☠️☠️☠️ This is generated code, modify at your own risk
public final class ShowcaseEventStreamsApi: ShowcaseEventStreamsApiAsyncAwaitProtocol, Sendable {
    private let client: any RestClientProtocol
    public init(client: any RestClientProtocol) {
        self.client = client
    }
    public func watchNotifications(request: WatchNotificationsOperation.Request) async throws -> AsyncThrowingStream<StreamMessage<WatchNotificationsOperation.Event>, any Error> {
        let events = try await client.serverSentEvents(
            request: request,
            validStatusCode: [200]
        )
        // Capturing the client keeps its network session open while the stream is iterated.
        let client = self.client
        return .decoding(events) { serverSentEvent in
            try WatchNotificationsOperation.Event(serverSentEvent: serverSentEvent, decoder: client.decoder).map {
        StreamMessage(event: $0, id: serverSentEvent.id)
            }
        }
    }
    public func generateReport(request: GenerateReportOperation.Request) async throws -> AsyncThrowingStream<GenerateReportOperation.Event, any Error> {
        var adaptedRequest = request
        if adaptedRequest.apiKey.isEmpty {
            adaptedRequest.apiKey = try await client.requireApiKey()
        }
        let events = try await client.serverSentEvents(
            request: adaptedRequest,
            validStatusCode: [200]
        )
        // Capturing the client keeps its network session open while the stream is iterated.
        let client = self.client
        return .decoding(events) { serverSentEvent in
            try GenerateReportOperation.Event(serverSentEvent: serverSentEvent, decoder: client.decoder)
        }
    }
}