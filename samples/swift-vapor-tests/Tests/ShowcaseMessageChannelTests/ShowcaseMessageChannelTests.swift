import App
import Foundation
import NIOCore
import NIOWebSocket
import Testing
import Vapor

/// Exercises the generated message-channel route of the Vapor sample over a real WebSocket.
@Suite(.timeLimit(.minutes(1))) struct ShowcaseMessageChannelTests {
    @Test func `say is accepted, then broadcast as a message from the nickname`() async throws {
        try await withChatServer { server in
            let client = try await server.connect()

            try await client.send(#"{"type":"say","data":{"request_id":"r1","text":"hello"}}"#)

            let accepted = try await client.nextMessage()
            #expect(accepted["type"] as? String == "accepted")
            let receipt = try #require(accepted["data"] as? [String: Any])
            #expect(receipt["request_id"] as? String == "r1")
            let messageId = try #require(receipt["message_id"] as? String)
            let message = try await client.nextMessage()
            #expect(message["type"] as? String == "message")
            let data = try #require(message["data"] as? [String: Any])
            #expect(data["message_id"] as? String == messageId)
            #expect(data["author"] as? String == "ada")
            #expect(data["text"] as? String == "hello")
            let milliseconds = ISO8601DateFormatter()
            milliseconds.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
            #expect((data["sent_at"] as? String).flatMap(milliseconds.date(from:)) != nil)
        }
    }

    @Test func `blank text is rejected and typing is announced with the default author`() async throws {
        try await withChatServer { server in
            let client = try await server.connect(path: "/showcase/rooms/lobby/chat")

            try await client.send(#"{"type":"say","data":{"request_id":"r2","text":"  "}}"#)
            try await client.send(#"{"type":"typing"}"#)

            let rejected = try await client.nextMessage()
            #expect(rejected["type"] as? String == "rejected")
            #expect((rejected["data"] as? [String: Any])?["request_id"] as? String == "r2")
            #expect((rejected["data"] as? [String: Any])?["reason"] is String)
            let typing = try await client.nextMessage()
            #expect(typing["type"] as? String == "member_typing")
            #expect((typing["data"] as? [String: Any])?["nickname"] as? String == "anonymous")
        }
    }

    @Test func `a message without data omits data, and the finished sequence closes with 1000`() async throws {
        try await withChatServer { server in
            let client = try await server.connect()

            try await client.send(#"{"type":"say","data":{"request_id":"r3","text":"/close"}}"#)

            #expect(await client.next() == .text(#"{"type":"room_closing"}"#))
            #expect(await client.next() == .closed(.normalClosure))
        }
    }

    @Test func `unknown message types are skipped`() async throws {
        try await withChatServer { server in
            let client = try await server.connect()

            try await client.send(#"{"type":"wave","data":{"hand":"left"}}"#)
            try await client.send(#"{"type":"typing"}"#)

            let typing = try await client.nextMessage()
            #expect(typing["type"] as? String == "member_typing")
        }
    }

    @Test(arguments: [
        "not json",
        #"["typing"]"#,
        #"{"data":{}}"#,
        #"{"type":7}"#,
        #"{"type":"say","data":{"request_id":"r4","text":7}}"#,
        #"{"type":"say"}"#
    ])
    func `a malformed frame or undecodable declared data closes with 1007`(frame: String) async throws {
        try await withChatServer { server in
            let client = try await server.connect()

            try await client.send(frame)

            #expect(await client.closeCode() == .dataInconsistentWithMessage)
        }
    }

    @Test func `a binary frame closes with 1003`() async throws {
        try await withChatServer { server in
            let client = try await server.connect()

            try await client.socket.send(raw: Array(#"{"type":"typing"}"#.utf8), opcode: .binary)

            #expect(await client.closeCode() == .unacceptableData)
        }
    }

    @Test func `a message over 1 MiB closes with 1009 by default`() async throws {
        try await withChatServer { server in
            let client = try await server.connect()
            let text = String(repeating: "a", count: 1 << 20)

            try await client.send(#"{"type":"say","data":{"request_id":"r5","text":"\#(text)"}}"#)

            #expect(await client.closeCode() == .messageTooLarge)
        }
    }

    @Test func `a fragmented message over the configured size closes with 1009`() async throws {
        try await withChatServer(configuration: GeneratedMessageChannelConfiguration(maxMessageSize: 64)) { server in
            let client = try await server.connect()
            let frame = Array(#"{"type":"say","data":{"request_id":"r6","text":"\#(String(repeating: "a", count: 40))"}}"#.utf8)

            try await client.socket.send(raw: frame[..<40], opcode: .text, fin: false)
            try await client.socket.send(raw: frame[40...], opcode: .continuation, fin: true)

            #expect(await client.closeCode() == .messageTooLarge)
        }
    }

    @Test func `a message within the configured size is delivered`() async throws {
        try await withChatServer(configuration: GeneratedMessageChannelConfiguration(maxMessageSize: 64)) { server in
            let client = try await server.connect()

            try await client.send(#"{"type":"typing"}"#)

            #expect(try await client.nextMessage()["type"] as? String == "member_typing")
        }
    }

    @Test func `a client message over the configured buffer closes with 1008`() async throws {
        try await withChatServer(configuration: GeneratedMessageChannelConfiguration(incomingBufferSize: 2), service: IdleChatService()) { server in
            let client = try await server.connect()

            for _ in 0 ..< 3 {
                try await client.send(#"{"type":"typing"}"#)
            }

            #expect(await client.closeCode() == .policyViolation)
        }
    }

    @Test func `a client message within the configured buffer keeps the channel open`() async throws {
        try await withChatServer(configuration: GeneratedMessageChannelConfiguration(incomingBufferSize: 2), service: IdleChatService()) { server in
            let client = try await server.connect()

            for _ in 0 ..< 2 {
                try await client.send(#"{"type":"typing"}"#)
            }

            #expect(await client.next(within: 0.5) == nil)
        }
    }

    @Test func `a server sequence that throws closes with 1011`() async throws {
        try await withChatServer(service: FailingChatService()) { server in
            let client = try await server.connect()

            #expect(await client.closeCode() == .unexpectedServerError)
        }
    }

    @Test func `an invalid server message closes with 1011`() async throws {
        try await withChatServer(configure: registerInvalidMessageRoute) { server in
            let client = try await server.connect(path: "/invalid")

            #expect(await client.closeCode() == .unexpectedServerError)
        }
    }

    @Test func `security, request checks and handler errors refuse the handshake with their HTTP responses`() async throws {
        try await withChatServer(service: RefusingChatService()) { server in
            let unauthorized = try await server.rawHandshake(headers: [])
            let refused = try await server.rawHandshake()

            #expect(try await unauthorized.responseHead().status == 401)
            #expect(try await refused.responseHead().status == 404)
            for connection in [unauthorized, refused] {
                #expect(try await connection.responseHead().headers["content-type"]?.hasPrefix("application/json") == true)
            }
        }
    }

    @Test func `a plain GET gets 426 Upgrade Required without calling the handler`() async throws {
        try await withChatServer { server in
            let response = try await server.rawRequest(headers: [("Authorization", "Bearer sample")])

            let head = try await response.responseHead()
            #expect(head.status == 426)
            #expect(head.headers["upgrade"] == "websocket")
            #expect(server.recorder.requests.isEmpty)
        }
    }

    @Test func `a malformed handshake is refused without calling the handler`() async throws {
        try await withChatServer { server in
            let response = try await server.rawHandshake(headers: [("Authorization", "Bearer sample"), ("Sec-WebSocket-Version", "8")])

            #expect(try await response.responseHead().status == 400)
            #expect(server.recorder.requests.isEmpty)
        }
    }

    @Test func `headers carried as subprotocol entries authorize the channel and reach the handler`() async throws {
        try await withChatServer { server in
            let entries = [
                "roundtrip",
                "roundtrip.header.\(base64URL("Authorization")).\(base64URL("Bearer sample"))",
                "roundtrip.header.\(base64URL("X-Client-Version")).\(base64URL("2.1.0"))"
            ]
            let connection = try await server.rawHandshake(headers: [("Sec-WebSocket-Protocol", entries.joined(separator: ", "))])

            let head = try await connection.responseHead()
            #expect(head.status == 101)
            #expect(head.headers["sec-websocket-protocol"] == "roundtrip")
            #expect(server.recorder.requests.map(\.clientVersion) == ["2.1.0"])
            #expect(server.recorder.requests.map(\.apiKey) == ["Bearer sample"])
        }
    }

    @Test func `a header the request carries wins over a subprotocol entry`() async throws {
        try await withChatServer { server in
            let entries = ["roundtrip", "roundtrip.header.\(base64URL("X-Client-Version")).\(base64URL("2.1.0"))"]
            let connection = try await server.rawHandshake(headers: [
                ("Authorization", "Bearer sample"),
                ("X-Client-Version", "3.0.0"),
                ("Sec-WebSocket-Protocol", entries.joined(separator: ","))
            ])

            #expect(try await connection.responseHead().status == 101)
            #expect(server.recorder.requests.map(\.clientVersion) == ["3.0.0"])
        }
    }

    @Test func `subprotocol entries cannot forge headers that browsers and proxies set`() async throws {
        let app = try await Application.make(.testing)
        let names = ["Cookie", "Origin", "Forwarded", "X-Forwarded-For", "x-real-ip", "Sec-Fetch-Site", "Proxy-Authorization", "X-Tenant-Id"]
        let entries = names.map { "roundtrip.header.\(base64URL($0)).\(base64URL("forged"))" }
        let request = Request(application: app, headers: [
            "Upgrade": "websocket",
            "Connection": "Upgrade",
            "Sec-WebSocket-Version": "13",
            "Sec-WebSocket-Key": "dGhlIHNhbXBsZSBub25jZQ==",
            "Sec-WebSocket-Protocol": entries.joined(separator: ",")
        ], on: app.eventLoopGroup.next())

        _ = try GeneratedMessageChannel<ShowcaseWebSocketsChatOperationClientMessage, ShowcaseWebSocketsChatOperationServerMessage>(request: request)

        #expect(request.headers.filter { $0.value == "forged" }.map(\.name) == ["X-Tenant-Id"])
        try await app.asyncShutdown()
    }

    @Test func `a client that offers no subprotocol is accepted without one`() async throws {
        try await withChatServer { server in
            let connection = try await server.rawHandshake(headers: [("Authorization", "Bearer sample"), ("X-Client-Version", "3.0.0")])

            let head = try await connection.responseHead()
            #expect(head.status == 101)
            #expect(head.headers["sec-websocket-protocol"] == nil)
            #expect(server.recorder.requests.map(\.clientVersion) == ["3.0.0"])
        }
    }

    @Test func `subprotocol entries without the roundtrip subprotocol select none`() async throws {
        try await withChatServer { server in
            let entry = "roundtrip.header.\(base64URL("Authorization")).\(base64URL("Bearer sample"))"
            let connection = try await server.rawHandshake(headers: [("Sec-WebSocket-Protocol", entry)])

            let head = try await connection.responseHead()
            #expect(head.status == 101)
            #expect(head.headers["sec-websocket-protocol"] == nil)
        }
    }

    @Test func `the server pings at the configured interval`() async throws {
        try await withChatServer(configuration: GeneratedMessageChannelConfiguration(pingInterval: 0.1)) { server in
            let client = try await server.connect()

            #expect(await eventually(within: 2) { client.pings >= 3 ? true : nil } == true)
            #expect(await client.next(within: 0.1) == nil)
        }
    }

    @Test func `a client that does not answer the previous ping is terminated`() async throws {
        try await withChatServer(configuration: GeneratedMessageChannelConfiguration(pingInterval: 0.1)) { server in
            let connection = try await server.rawHandshake()

            #expect(try await connection.responseHead().status == 101)
            #expect(await connection.isClosed(within: 2))
            #expect(connection.frames.first == 0x89)
        }
    }

    @Test func `a client close ends the client messages and cancels the server messages`() async throws {
        try await withChatServer { server in
            let client = try await server.connect()
            try await client.send(#"{"type":"typing"}"#)
            _ = try await client.nextMessage()

            try await client.socket.close(code: .normalClosure)

            #expect(await eventually(within: 2) { server.recorder.cancellations == 1 ? true : nil } == true)
        }
    }

    @Test func `a client disconnect cancels the server messages`() async throws {
        try await withChatServer { server in
            let connection = try await server.rawHandshake()
            #expect(try await connection.responseHead().status == 101)

            try await connection.channel.close()

            #expect(await eventually(within: 2) { server.recorder.cancellations == 1 ? true : nil } == true)
        }
    }

    @Test func `the client messages end normally on 1000 and throw the close code otherwise`() async throws {
        for (code, expected) in [(WebSocketErrorCode.normalClosure, nil), (.goingAway, 1001)] as [(WebSocketErrorCode, Int?)] {
            let ending = ChatEnding()
            try await withChatServer(service: ending) { server in
                let client = try await server.connect()

                try await client.socket.close(code: code)

                let result = await eventually(within: 2) { ending.result }
                #expect(result == .some(expected.map(GeneratedMessageChannelClosed.init(code:))))
            }
        }
    }

    /// The sample service cancels its reader when its server messages are cancelled, as most services do.
    @Test func `a service that stops reading when cancelled still sees how the channel closed`() async throws {
        for (code, expected) in [(WebSocketErrorCode.normalClosure, nil), (.goingAway, 1001), (.unexpectedServerError, 1011)] as [(WebSocketErrorCode, Int?)] {
            let ending = ChatEnding(stopsReadingWhenCancelled: true)
            try await withChatServer(service: ending) { server in
                try await server.connect().socket.close(code: code)

                let result = await eventually(within: 5) { ending.result }
                #expect(result == .some(expected.map(GeneratedMessageChannelClosed.init(code:))))
            }
        }
        let ending = ChatEnding(stopsReadingWhenCancelled: true)
        try await withChatServer(service: ending) { server in
            let connection = try await server.rawHandshake()
            #expect(try await connection.responseHead().status == 101)
            try await connection.channel.close()

            let result = await eventually(within: 5) { ending.result }
            #expect(result == .some(GeneratedMessageChannelClosed(code: 1006)))
        }
    }
}

/// Opens the channel and keeps the client messages without consuming them.
private struct IdleChatService: ShowcaseWebSocketsService {
    func chat(
        _: ShowcaseWebSocketsChatOperationRequest,
        messages: AsyncThrowingStream<ShowcaseWebSocketsChatOperationClientMessage, any Error>,
    ) async throws -> AsyncThrowingStream<ShowcaseWebSocketsChatOperationServerMessage, any Error> {
        AsyncThrowingStream { continuation in
            continuation.onTermination = { _ in _ = messages }
        }
    }
}

/// Returns server messages that fail at once.
private struct FailingChatService: ShowcaseWebSocketsService {
    func chat(
        _: ShowcaseWebSocketsChatOperationRequest,
        messages _: AsyncThrowingStream<ShowcaseWebSocketsChatOperationClientMessage, any Error>,
    ) async throws -> AsyncThrowingStream<ShowcaseWebSocketsChatOperationServerMessage, any Error> {
        AsyncThrowingStream { $0.finish(throwing: Abort(.internalServerError)) }
    }
}

/// Throws before returning, so the handshake is refused.
private struct RefusingChatService: ShowcaseWebSocketsService {
    func chat(
        _: ShowcaseWebSocketsChatOperationRequest,
        messages _: AsyncThrowingStream<ShowcaseWebSocketsChatOperationClientMessage, any Error>,
    ) async throws -> AsyncThrowingStream<ShowcaseWebSocketsChatOperationServerMessage, any Error> {
        throw Abort(.notFound, reason: "Unknown room")
    }
}

/// Records how the client messages ended: `nil` normally, or the close error.
private final class ChatEnding: ShowcaseWebSocketsService, @unchecked Sendable {
    private let stopsReadingWhenCancelled: Bool
    private let lock = NSLock()
    private var ending: GeneratedMessageChannelClosed??

    init(stopsReadingWhenCancelled: Bool = false) {
        self.stopsReadingWhenCancelled = stopsReadingWhenCancelled
    }

    var result: GeneratedMessageChannelClosed?? {
        lock.withLock { ending }
    }

    func chat(
        _: ShowcaseWebSocketsChatOperationRequest,
        messages: AsyncThrowingStream<ShowcaseWebSocketsChatOperationClientMessage, any Error>,
    ) async throws -> AsyncThrowingStream<ShowcaseWebSocketsChatOperationServerMessage, any Error> {
        let reader = Task {
            var closed: GeneratedMessageChannelClosed?
            do {
                for try await _ in messages {}
            } catch {
                closed = error as? GeneratedMessageChannelClosed
            }
            lock.withLock { ending = .some(closed) }
        }
        return AsyncThrowingStream { continuation in
            continuation.onTermination = { [stopsReadingWhenCancelled] _ in
                if stopsReadingWhenCancelled {
                    reader.cancel()
                }
            }
        }
    }
}

/// A server message whose data JSON cannot encode.
private struct InvalidServerMessage: GeneratedServerChannelMessage {
    func generatedChannelFrame() throws -> String {
        try GeneratedChannelFrame.encode(type: "score", data: Double.nan)
    }
}

/// Serves `/invalid`, a channel whose only server message fails validation.
private func registerInvalidMessageRoute(_ app: Application) {
    app.get("invalid") { request in
        let channel = try GeneratedMessageChannel<ShowcaseWebSocketsChatOperationClientMessage, InvalidServerMessage>(request: request)
        return channel.upgrade(serverMessages: AsyncThrowingStream { $0.yield(InvalidServerMessage()) })
    }
}
