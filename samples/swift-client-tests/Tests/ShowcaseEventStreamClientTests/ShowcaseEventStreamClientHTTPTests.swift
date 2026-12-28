import Api
import Foundation
import RoundTrip
import RoundTripREST
import Testing
#if canImport(Combine)
    import Combine
#endif

/// Exercises the generated event-stream client of the Swift client sample over real HTTP.
@Suite(.timeLimit(.minutes(1))) struct ShowcaseEventStreamClientHTTPTests {
    typealias ReportEvent = ShowcaseEventStreamsApi.GenerateReportOperation.Event
    typealias NotificationEvent = ShowcaseEventStreamsApi.WatchNotificationsOperation.Event

    @Test func `declared events decode and undeclared events are skipped`() async throws {
        try await withEventStreamTestServer { server in
            let api = ShowcaseEventStreamsApi(client: makeClient(server))

            let events = try await api.generateReport(request: .init(body: .init(query: "events")))
            var received: [ReportEvent] = []
            for try await event in events {
                received.append(event)
            }

            try #require(received.count == 3)
            guard case let .progress(progress) = received[0] else {
                Issue.record("Expected progress, got \(received[0])")
                return
            }
            #expect(progress.percent == 50)
            guard case let .rowReady(row) = received[1] else {
                Issue.record("Expected rowReady, got \(received[1])")
                return
            }
            #expect(row.index == 0)
            #expect(row.value == "q")
            guard case let .completed(summary) = received[2] else {
                Issue.record("Expected completed, got \(received[2])")
                return
            }
            #expect(summary.rowCount == 1)
            #expect(summary.completedAt == Date(timeIntervalSince1970: 0))
        }
    }

    @Test func `a declared event with undecodable data ends the stream with a decoding error`() async throws {
        try await withEventStreamTestServer { server in
            let api = ShowcaseEventStreamsApi(client: makeClient(server))

            let events = try await api.generateReport(request: .init(body: .init(query: "undecodable")))
            var received: [ReportEvent] = []
            let error = await #expect(throws: ApiError.self) {
                for try await event in events {
                    received.append(event)
                }
            }

            guard case let .responseDecodingFailed(data, _) = error else {
                Issue.record("Expected responseDecodingFailed, got \(String(describing: error))")
                return
            }
            #expect(data == Data(#"{"index":"zero","value":"q"}"#.utf8))
            try #require(received.count == 1)
            guard case .progress = received[0] else {
                Issue.record("Expected progress, got \(received[0])")
                return
            }
        }
    }

    /// The Express backend aborts a stream this way. A connection that closes between two chunks would look like the end
    /// of the stream to the `URLSession` of Apple platforms.
    @Test func `a connection that closes inside a chunk ends the stream with an error`() async throws {
        let ended = "1e\r\nevent: heartbeat\nid: 8\ndata:\n\n\r\n0\r\n\r\n"
        let aborted = "1e\r\nevent: heartbeat\nid: 8\ndata:\n\n\r\n1\r\n"

        try await withFixedResponseServer(chunks: ended) { baseURL in
            let api = ShowcaseEventStreamsApi(client: makeClient(baseURL))
            var received: [String?] = []
            for try await message in try await api.watchNotifications(request: .init()) {
                received.append(message.id)
            }
            #expect(received == ["8"])
        }
        try await withFixedResponseServer(chunks: aborted) { baseURL in
            let api = ShowcaseEventStreamsApi(client: makeClient(baseURL))
            let messages = try await api.watchNotifications(request: .init())
            await #expect(throws: (any Error).self) {
                for try await _ in messages {}
            }
        }
    }

    @Test func `a rejected request throws its status before the stream opens`() async throws {
        try await withEventStreamTestServer { server in
            let api = ShowcaseEventStreamsApi(client: makeClient(server, apiKey: "wrong"))

            let error = await #expect(throws: ApiError.self) {
                _ = try await api.generateReport(request: .init(body: .init(query: "events")))
            }

            guard case let .invalidStatusCode(status, _) = error else {
                Issue.record("Expected invalidStatusCode, got \(String(describing: error))")
                return
            }
            #expect(status == 401)
        }
    }

    @Test func `resumable streams yield data-less events with the last event id carried forward`() async throws {
        try await withEventStreamTestServer { server in
            let api = ShowcaseEventStreamsApi(client: makeClient(server))

            let messages = try await api.watchNotifications(request: .init(lastEventId: "6"))
            var received: [StreamMessage<NotificationEvent>] = []
            for try await message in messages {
                received.append(message)
            }

            #expect(await server.observations.lastEventIDs == ["6"])
            #expect(received.map(\.id) == ["7", "7"])
            for message in received {
                guard case .heartbeat = message.event else {
                    Issue.record("Expected heartbeat, got \(message.event)")
                    return
                }
            }
        }
    }

    @Test(arguments: [nil, ""])
    func `no last event id header is sent without a last event id`(lastEventId: String?) async throws {
        try await withEventStreamTestServer { server in
            let api = ShowcaseEventStreamsApi(client: makeClient(server))

            let messages = try await api.watchNotifications(request: .init(lastEventId: lastEventId))
            for try await _ in messages {}

            #expect(await server.observations.lastEventIDs == [nil])
        }
    }

    @Test func `cancelling the iteration closes the connection`() async throws {
        try await withEventStreamTestServer { server in
            let api = ShowcaseEventStreamsApi(client: makeClient(server))
            let received = Received()

            let consumer = Task {
                let messages = try await api.watchNotifications(request: .init(channel: "live"))
                for try await _ in messages {
                    await received.increment()
                }
            }
            #expect(await received.reached(2, within: 5))
            #expect(await !server.observations.disconnected(within: 0.3))
            consumer.cancel()
            #expect(await server.observations.disconnected(within: 5))
        }
    }
}

/// Counts the messages a consumer task received.
private actor Received {
    private var count = 0

    func increment() {
        count += 1
    }

    func reached(_ expected: Int, within seconds: Double) async -> Bool {
        let deadline = Date().addingTimeInterval(seconds)
        while count < expected, Date() < deadline {
            try? await Task.sleep(nanoseconds: 20_000_000)
        }
        return count >= expected
    }
}

private struct FixedBaseURL: BaseURLProvider {
    let baseURL: URL?
}

private struct FixedApiKey: ApiKeyProvider {
    let apiKey: String?
}

private func makeClient(_ server: EventStreamTestServer, apiKey: String = "sample") -> RestClient {
    makeClient(server.baseURL, apiKey: apiKey)
}

private func makeClient(_ baseURL: URL, apiKey: String = "sample") -> RestClient {
    #if canImport(Combine)
        RestClient(
            baseURLProvider: FixedBaseURL(baseURL: baseURL),
            apiKeyProvider: FixedApiKey(apiKey: apiKey),
            service: NetworkService(configuration: .ephemeral),
            headerProvider: nil,
            errorSubject: PassthroughSubject(),
        )
    #else
        RestClient(
            baseURLProvider: FixedBaseURL(baseURL: baseURL),
            apiKeyProvider: FixedApiKey(apiKey: apiKey),
            service: NetworkService(configuration: .ephemeral),
            headerProvider: nil,
        )
    #endif
}
