import Foundation
import Synchronization
import Testing
import Vapor

/// The rooms of the test server. The room ID picks what the server does once the channel opens.
enum Room: String {
    /// Serves the showcase chat: `say` with text answers `accepted` then `message`, `say` with blank text
    /// answers `rejected`, `say` with `/close` sends `room_closing` and closes with `1000`, and `typing`
    /// answers `member_typing`. The author is the `nickname` query parameter, or `anonymous`.
    case lobby
    /// Sends a message type the operation does not declare, then `room_closing`, then closes with `1000`.
    case unknownMessage = "unknown-message"
    /// Sends `member_typing`, then a `member_typing` whose data does not decode.
    case undecodable
    /// Sends a binary message.
    case binary
    /// Sends a `room_closing` message larger than 1 MiB.
    case oversized
    /// Sends ``MessageChannelTestServer/floodSize`` `member_typing` messages at once.
    case flood
    /// Closes with `1011`.
    case failing
}

/// A local Vapor server for `GET /showcase/rooms/{room_id}/chat` that requires `Authorization: sample`.
struct MessageChannelTestServer {
    static let floodSize = 5

    let baseURL: URL
    let observations: ChannelObservations
}

/// What the server saw of its clients.
final class ChannelObservations: Sendable {
    /// The headers and query of an accepted handshake.
    struct Handshake: Equatable {
        let authorization: String?
        let clientVersion: String?
        let nickname: String?
    }

    private struct State {
        var handshakes: [Handshake] = []
        var frames: [String] = []
        var floodsSent = 0
        var closedConnections = 0
        var openConnections: [WebSocket] = []
    }

    private let state = Mutex(State())

    var handshakes: [Handshake] {
        state.withLock(\.handshakes)
    }

    /// The text frames the server received, in order.
    var frames: [String] {
        state.withLock(\.frames)
    }

    var floodsSent: Int {
        state.withLock(\.floodsSent)
    }

    var closedConnections: Int {
        state.withLock(\.closedConnections)
    }

    fileprivate func record(_ handshake: Handshake) {
        state.withLock { $0.handshakes.append(handshake) }
    }

    fileprivate func record(frame: String) {
        state.withLock { $0.frames.append(frame) }
    }

    fileprivate func recordFloodSent() {
        state.withLock { $0.floodsSent += 1 }
    }

    fileprivate func opened(_ socket: WebSocket) {
        state.withLock { $0.openConnections.append(socket) }
    }

    fileprivate func closed(_ socket: WebSocket) {
        state.withLock { state in
            state.closedConnections += 1
            state.openConnections.removeAll { $0 === socket }
        }
    }

    /// Closes the connections still open, so the server stops without waiting for them.
    fileprivate func closeOpenConnections() async {
        for socket in state.withLock(\.openConnections) {
            try? await socket.close()
        }
    }
}

func withMessageChannelTestServer(_ body: (MessageChannelTestServer) async throws -> Void) async throws {
    let app = try await Application.make(.testing)
    let observations = ChannelObservations()
    do {
        app.get("showcase", "rooms", ":room_id", "chat") { request throws -> Response in
            guard request.headers.first(name: .authorization) == "sample" else {
                throw Abort(.unauthorized)
            }
            guard let room = request.parameters.get("room_id").flatMap(Room.init(rawValue:)) else {
                throw Abort(.notFound)
            }
            let nickname = request.query[String.self, at: "nickname"]
            observations.record(ChannelObservations.Handshake(
                authorization: request.headers.first(name: .authorization),
                clientVersion: request.headers.first(name: "X-Client-Version"),
                nickname: nickname
            ))
            return request.webSocket { _, socket in
                observations.opened(socket)
                socket.onClose.whenComplete { _ in
                    observations.closed(socket)
                }
                serve(room, on: socket, author: nickname ?? "anonymous", observations: observations)
            }
        }
        try await app.server.start(address: .hostname("127.0.0.1", port: 0))
        let port = try #require(app.http.server.shared.localAddress?.port)
        let baseURL = try #require(URL(string: "http://127.0.0.1:\(port)"))
        try await body(MessageChannelTestServer(baseURL: baseURL, observations: observations))
    } catch {
        await observations.closeOpenConnections()
        await app.server.shutdown()
        try? await app.asyncShutdown()
        throw error
    }
    await observations.closeOpenConnections()
    await app.server.shutdown()
    try await app.asyncShutdown()
}

private func serve(_ room: Room, on socket: WebSocket, author: String, observations: ChannelObservations) {
    switch room {
        case .lobby:
            socket.onText { socket, text in
                observations.record(frame: text)
                chat(text, on: socket, author: author)
            }
        case .unknownMessage:
            socket.send(#"{"type":"room_renamed","data":{"name":"attic"}}"#)
            socket.send(#"{"type":"room_closing"}"#)
            _ = socket.close(code: .normalClosure)
        case .undecodable:
            socket.send(#"{"type":"member_typing","data":{"nickname":"ada"}}"#)
            socket.send(#"{"type":"member_typing","data":{"nickname":7}}"#)
        case .binary:
            socket.send([1, 2, 3])
        case .oversized:
            socket.send(#"{"type":"room_closing","data":""# + String(repeating: "x", count: 1 << 20) + #""}"#)
        case .flood:
            for _ in 0 ..< MessageChannelTestServer.floodSize {
                socket.send(#"{"type":"member_typing","data":{"nickname":"ada"}}"#)
            }
            observations.recordFloodSent()
        case .failing:
            _ = socket.close(code: .unexpectedServerError)
    }
}

private func chat(_ text: String, on socket: WebSocket, author: String) {
    guard let frame = try? JSONSerialization.jsonObject(with: Data(text.utf8)) as? [String: Any],
          let type = frame["type"] as? String else {
        _ = socket.close(code: .unacceptableData)
        return
    }
    let data = frame["data"] as? [String: Any]
    switch type {
        case "say":
            let requestId = data?["request_id"] as? String ?? ""
            let said = data?["text"] as? String ?? ""
            if said == "/close" {
                socket.send(#"{"type":"room_closing"}"#)
                _ = socket.close(code: .normalClosure)
            } else if said.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                socket.send(json(type: "rejected", data: ["request_id": requestId, "reason": "Text is blank"]))
            } else {
                let messageId = UUID().uuidString
                socket.send(json(type: "accepted", data: ["request_id": requestId, "message_id": messageId]))
                socket.send(json(type: "message", data: [
                    "message_id": messageId,
                    "author": author,
                    "text": said,
                    "sent_at": "1970-01-01T00:00:00Z"
                ]))
            }
        case "typing":
            socket.send(json(type: "member_typing", data: ["nickname": author]))
        default:
            break
    }
}

private func json(type: String, data: [String: String]) -> String {
    let object: [String: Any] = ["type": type, "data": data]
    let bytes = try? JSONSerialization.data(withJSONObject: object, options: .sortedKeys)
    return bytes.flatMap { String(bytes: $0, encoding: .utf8) } ?? ""
}
