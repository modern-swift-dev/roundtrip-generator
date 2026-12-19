import Foundation
import Testing
import Vapor

/// A local HTTP server that writes fixed server-sent event frames for the showcase event-stream routes.
///
/// `POST /showcase/events/reports` requires `Authorization: sample` and answers the request's `query`:
/// `events` sends declared events with an undeclared one among them, `undecodable` sends a declared
/// event whose data does not decode. `GET /showcase/events/notifications` records the `Last-Event-ID`
/// header and sends two heartbeats; with `channel=live` it then stays open until the client disconnects.
struct EventStreamTestServer {
    let baseURL: URL
    let observations: Observations

    static let reportFrames = [
        "event: progress\ndata: {\"percent\":50}\n\n",
        "event: unknown_event\ndata: {\"percent\":75}\n\n",
        "event: row_ready\ndata: {\"index\":0,\"value\":\"q\"}\n\n",
        "event: completed\ndata: {\"row_count\":1,\"completed_at\":\"1970-01-01T00:00:00Z\"}\n\n"
    ]

    static let undecodableReportFrames = [
        "event: progress\ndata: {\"percent\":50}\n\n",
        "event: row_ready\ndata: {\"index\":\"zero\",\"value\":\"q\"}\n\n",
        "event: completed\ndata: {\"row_count\":1,\"completed_at\":\"1970-01-01T00:00:00Z\"}\n\n"
    ]

    /// The second heartbeat sets no ID, so the stream's last event ID carries over to it.
    static let notificationFrames = [
        "event: heartbeat\nid: 7\ndata:\n\n",
        "event: heartbeat\ndata:\n\n"
    ]
}

/// What the server saw of its clients.
actor Observations {
    /// The `Last-Event-ID` header of each notifications request, `nil` when it was not sent.
    private(set) var lastEventIDs: [String?] = []
    private var disconnects = 0

    func recordLastEventID(_ value: String?) {
        lastEventIDs.append(value)
    }

    func recordDisconnect() {
        disconnects += 1
    }

    /// Whether a live stream's client disconnected within `seconds`.
    func disconnected(within seconds: Double) async -> Bool {
        let deadline = Date().addingTimeInterval(seconds)
        while disconnects == 0, Date() < deadline {
            try? await Task.sleep(nanoseconds: 20_000_000)
        }
        return disconnects > 0
    }
}

private struct ReportQuery: Content {
    let query: String
}

func withEventStreamTestServer(_ body: (EventStreamTestServer) async throws -> Void) async throws {
    let app = try await Application.make(.testing)
    let observations = Observations()
    do {
        app.post("showcase", "events", "reports") { request async throws -> Response in
            guard request.headers.first(name: .authorization) == "sample" else {
                throw Abort(.unauthorized)
            }
            let query = try request.content.decode(ReportQuery.self).query
            let frames = query == "undecodable" ? EventStreamTestServer.undecodableReportFrames : EventStreamTestServer.reportFrames
            return eventStreamResponse(body: .init(string: frames.joined()))
        }
        app.get("showcase", "events", "notifications") { request async -> Response in
            await observations.recordLastEventID(request.headers.first(name: "Last-Event-ID"))
            let isLive = request.query[String.self, at: "channel"] == "live"
            return eventStreamResponse(body: .init(managedAsyncStream: { writer in
                for frame in EventStreamTestServer.notificationFrames {
                    try await writer.write(.buffer(ByteBuffer(string: frame)))
                }
                guard isLive else {
                    return
                }
                // Writing keep-alive comments until one fails is how the server notices the disconnect.
                do {
                    while true {
                        try await Task.sleep(nanoseconds: 50_000_000)
                        try await writer.write(.buffer(ByteBuffer(string: ": keep-alive\n\n")))
                    }
                } catch {
                    await observations.recordDisconnect()
                    throw error
                }
            }))
        }
        try await app.server.start(address: .hostname("127.0.0.1", port: 0))
        let port = try #require(app.http.server.shared.localAddress?.port)
        let baseURL = try #require(URL(string: "http://127.0.0.1:\(port)"))
        try await body(EventStreamTestServer(baseURL: baseURL, observations: observations))
    } catch {
        await app.server.shutdown()
        try? await app.asyncShutdown()
        throw error
    }
    await app.server.shutdown()
    try await app.asyncShutdown()
}

private func eventStreamResponse(body: Response.Body) -> Response {
    Response(status: .ok, headers: ["Content-Type": "text/event-stream", "Cache-Control": "no-cache"], body: body)
}
