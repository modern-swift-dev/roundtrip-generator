import App
import AsyncHTTPClient
import Foundation
import NIOCore
import Testing
import Vapor

/// Exercises the generated event-stream routes of the Vapor sample over real HTTP.
@Suite(.timeLimit(.minutes(1))) struct ShowcaseEventStreamHTTPTests {
    @Test func `report stream frames every event and sets stream headers`() async throws {
        try await withSampleServer { server in
            let response = try await server.report(query: "q")

            #expect(response.status == .ok)
            #expect(response.headers.first(name: "Content-Type") == "text/event-stream")
            #expect(response.headers.first(name: "Cache-Control") == "no-cache")
            #expect(response.headers.first(name: "X-Accel-Buffering") == "no")
            var reader = EventStreamReader(response)
            let body = try await reader.readToEnd()
            let frames = body.components(separatedBy: "\n\n").filter { !$0.isEmpty }
            try #require(frames.count == 3)
            #expect(frames[0] == "event: progress\ndata: {\"percent\":50}")
            #expect(frames[1].hasPrefix("event: row_ready\ndata: {"))
            #expect(frames[2].hasPrefix("event: completed\ndata: {"))
            #expect(!body.contains("id:"))
            let row = try JSONDecoder().decode(ShowcaseEventStreamsReportRow.self, from: Data(frames[1].dropFirst("event: row_ready\ndata: ".count).utf8))
            #expect(row.index == 0)
            #expect(row.value == "q")
        }
    }

    @Test func `resumable stream writes ids and an empty data line for data-less events`() async throws {
        try await withSampleServer { server in
            let response = try await server.notifications()

            #expect(response.status == .ok)
            var reader = EventStreamReader(response)
            let body = try await reader.read(until: "event: heartbeat\nid: 2\ndata:\n\n")
            #expect(body.hasPrefix("event: notification\nid: 1\ndata: {"))
        }
    }

    @Test func `last event id resumes after the given event`() async throws {
        try await withSampleServer { server in
            let response = try await server.notifications(headers: [("Last-Event-ID", "1")])

            var reader = EventStreamReader(response)
            let body = try await reader.read(until: "\n\n")
            #expect(body == "event: heartbeat\nid: 2\ndata:\n\n")
        }
    }

    @Test func `idle streams send keep-alive comments at the configured interval`() async throws {
        try await withSampleServer(keepAliveInterval: 0.1) { server in
            let response = try await server.notifications()

            var reader = EventStreamReader(response)
            let body = try await reader.read(until: ": keep-alive\n\n")
            #expect(body.hasSuffix("data:\n\n: keep-alive\n\n"))
        }
    }

    @Test func `errors before the first event keep their responses`() async throws {
        try await withSampleServer { server in
            let unauthorized = try await server.report(query: "q", headers: [])
            let unknownChannel = try await server.notifications(query: "channel=unknown")
            let unexpectedStatus = try await server.report(query: "status")

            #expect(unauthorized.status == .unauthorized)
            #expect(unknownChannel.status == .notFound)
            #expect(unexpectedStatus.status == .internalServerError)
            for response in [unauthorized, unknownChannel, unexpectedStatus] {
                #expect(response.headers.first(name: "Content-Type")?.hasPrefix("application/json") == true)
            }
        }
    }

    @Test func `an event that fails validation aborts the connection`() async throws {
        try await withSampleServer { server in
            let response = try await server.report(query: "invalid")

            var reader = EventStreamReader(response)
            _ = try await reader.read(until: "event: progress\ndata: {\"percent\":50}\n\n")
            await #expect(throws: (any Error).self) {
                try await reader.readToEnd()
            }
            #expect(reader.text == "event: progress\ndata: {\"percent\":50}\n\n")
        }
    }

    @Test func `a handler error after the first event aborts the connection`() async throws {
        try await withSampleServer { server in
            let response = try await server.report(query: "fail")

            var reader = EventStreamReader(response)
            _ = try await reader.read(until: "\n\n")
            await #expect(throws: (any Error).self) {
                try await reader.readToEnd()
            }
        }
    }

    @Test func `a client disconnect cancels the handler's events`() async throws {
        try await withSampleServer(keepAliveInterval: 0.1) { server in
            let client = Task {
                var reader = try EventStreamReader(await server.notifications())
                _ = try await reader.read(until: "event: heartbeat")
                try await Task.sleep(nanoseconds: 60_000_000_000)
            }
            #expect(await server.nextCancellation() == nil)
            client.cancel()
            #expect(await server.nextCancellation() == "watchNotifications")
        }
    }

    @Test func `data with several lines is split into several data lines`() throws {
        var event = GeneratedServerSentEvent(name: "note")
        event.data = "a\nb\r\nc"
        event.id = "7"

        #expect(try event.frame() == "event: note\nid: 7\ndata: a\ndata: b\ndata: c\n\n")
        event.id = "7\n8"
        #expect(throws: (any Error).self) { try event.frame() }
    }

    @Test func `only CR, LF and CRLF split data and reject ids`() throws {
        var event = GeneratedServerSentEvent(name: "note")
        event.data = "a\rb\u{2028}c\u{85}d\u{0B}e\u{0C}f"
        #expect(try event.frame() == "event: note\ndata: a\ndata: b\u{2028}c\u{85}d\u{0B}e\u{0C}f\n\n")

        event.data = "x"
        event.id = "7\u{2028}8"
        #expect(try event.frame() == "event: note\nid: 7\u{2028}8\ndata: x\n\n")
        event.id = "7\r8"
        #expect(throws: (any Error).self) { try event.frame() }
    }

    @Test func `unicode line separators inside data stay on one data line over HTTP`() async throws {
        let query = "a\u{2028}b\u{85}c"
        try await withSampleServer { server in
            let response = try await server.report(query: query)

            var reader = EventStreamReader(response)
            let body = try await reader.readToEnd()
            let rowFrame = body.components(separatedBy: "\n\n").first { $0.hasPrefix("event: row_ready\n") }
            let frame = try #require(rowFrame)
            let dataLines = frame.components(separatedBy: "\n").filter { $0.hasPrefix("data:") }
            try #require(dataLines.count == 1)
            let row = try JSONDecoder().decode(ShowcaseEventStreamsReportRow.self, from: Data(dataLines[0].dropFirst("data: ".count).utf8))
            #expect(row.value == query)
        }
    }
}

/// A running sample server and an HTTP client connected to it.
private struct SampleServer {
    let baseURL: String
    let client: HTTPClient
    let cancellations: Cancellations

    func report(query: String, headers: [(String, String)] = [("Authorization", "Bearer sample")]) async throws -> HTTPClientResponse {
        var request = HTTPClientRequest(url: "\(baseURL)/showcase/events/reports")
        request.method = .POST
        request.headers.add(name: "Content-Type", value: "application/json")
        request.headers.add(contentsOf: headers)
        request.body = .bytes(ByteBuffer(string: #"{"query":"\#(query)"}"#))
        return try await client.execute(request, timeout: .seconds(30))
    }

    func notifications(query: String? = nil, headers: [(String, String)] = []) async throws -> HTTPClientResponse {
        var request = HTTPClientRequest(url: "\(baseURL)/showcase/events/notifications\(query.map { "?\($0)" } ?? "")")
        request.headers.add(contentsOf: headers)
        return try await client.execute(request, timeout: .seconds(30))
    }

    /// The next operation whose events were cancelled, or `nil` when none is cancelled within a second.
    func nextCancellation() async -> String? {
        await cancellations.next(within: 1)
    }
}

/// Records the operations whose handler events were cancelled.
private actor Cancellations {
    private var operations: [String] = []

    func record(_ operation: String) {
        operations.append(operation)
    }

    func next(within seconds: Double) async -> String? {
        let deadline = Date().addingTimeInterval(seconds)
        while operations.isEmpty, Date() < deadline {
            try? await Task.sleep(nanoseconds: 20_000_000)
        }
        return operations.isEmpty ? nil : operations.removeFirst()
    }
}

/// Reads an event-stream body incrementally.
private struct EventStreamReader {
    private var iterator: HTTPClientResponse.Body.AsyncIterator
    private(set) var text = ""

    init(_ response: HTTPClientResponse) {
        iterator = response.body.makeAsyncIterator()
    }

    mutating func read(until marker: String) async throws -> String {
        while !text.contains(marker) {
            guard let buffer = try await iterator.next() else {
                Issue.record("The stream ended before \(marker.debugDescription): \(text.debugDescription)")
                return text
            }
            text += String(buffer: buffer)
        }
        return text
    }

    mutating func readToEnd() async throws -> String {
        while let buffer = try await iterator.next() {
            text += String(buffer: buffer)
        }
        return text
    }
}

private func withSampleServer(
    keepAliveInterval: TimeInterval = 0.2,
    _ body: (SampleServer) async throws -> Void,
) async throws {
    let app = try await Application.make(.testing)
    let client = HTTPClient(eventLoopGroupProvider: .singleton)
    let cancellations = Cancellations()
    do {
        app.generatedEventStreams = GeneratedEventStreamConfiguration(keepAliveInterval: keepAliveInterval)
        let service = ShowcaseEventStreamsSampleService { operation in
            Task { await cancellations.record(operation) }
        }
        try ShowcaseEventStreamsController(service: service, security: SampleSecurityMiddleware()).register(routes: app)
        try await app.server.start(address: .hostname("127.0.0.1", port: 0))
        let port = try #require(app.http.server.shared.localAddress?.port)
        try await body(SampleServer(baseURL: "http://127.0.0.1:\(port)", client: client, cancellations: cancellations))
    } catch {
        try? await client.shutdown()
        await app.server.shutdown()
        try? await app.asyncShutdown()
        throw error
    }
    try await client.shutdown()
    await app.server.shutdown()
    try await app.asyncShutdown()
}
