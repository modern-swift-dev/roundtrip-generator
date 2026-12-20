import App
import Foundation
import NIOCore
import NIOPosix
import NIOWebSocket
import Testing
import Vapor

/// A running sample server that serves the showcase chat.
struct ChatServer {
    let port: Int
    let recorder: ChatRecorder
    let connections: OpenConnections

    /// Opens the chat with a WebSocket client, sending `Authorization: Bearer sample` unless `headers` says otherwise.
    func connect(
        path: String = "/showcase/rooms/lobby/chat?nickname=ada",
        headers: HTTPHeaders = ["Authorization": "Bearer sample"],
    ) async throws -> ChatClient {
        let client = ChatClient()
        let parts = path.split(separator: "?", maxSplits: 1).map(String.init)
        // `WebSocket.connect(to:)` drops the query, so pass it on its own.
        try await WebSocket.connect(
            scheme: "ws",
            host: "127.0.0.1",
            port: port,
            path: parts[0],
            query: parts.count > 1 ? parts[1] : nil,
            headers: headers,
            on: MultiThreadedEventLoopGroup.singleton,
        ) { socket in
            client.attach(socket)
        }.get()
        // The upgrade may finish after `connect` returns.
        let socket = try #require(await eventually(within: 5) { client.attachedSocket })
        connections.add { try? await socket.close(code: .goingAway) }
        return client
    }

    /// Sends a handshake over a raw TCP connection, which never answers pings.
    func rawHandshake(
        path: String = "/showcase/rooms/lobby/chat",
        headers: [(String, String)] = [("Authorization", "Bearer sample")],
    ) async throws -> RawConnection {
        let handshake = [
            ("Upgrade", "websocket"),
            ("Connection", "Upgrade"),
            ("Sec-WebSocket-Key", "dGhlIHNhbXBsZSBub25jZQ=="),
            ("Sec-WebSocket-Version", "13")
        ]
        return try await rawRequest(path: path, headers: handshake + headers)
    }

    /// Sends a `GET` over a raw TCP connection.
    func rawRequest(
        path: String = "/showcase/rooms/lobby/chat",
        headers: [(String, String)],
    ) async throws -> RawConnection {
        let connection = try await RawConnection.open(port: port, path: path, headers: headers)
        connections.add { try? await connection.channel.close() }
        return connection
    }
}

/// Closes the connections a test opened, so the server can shut down.
final class OpenConnections: @unchecked Sendable {
    private let lock = NSLock()
    private var closers: [@Sendable () async -> Void] = []

    func add(_ closer: @escaping @Sendable () async -> Void) {
        lock.withLock { closers.append(closer) }
    }

    func closeAll() async {
        for closer in lock.withLock({ closers }) {
            await closer()
        }
    }
}

/// Records what the sample chat service saw.
final class ChatRecorder: @unchecked Sendable {
    private let lock = NSLock()
    private var requestValues: [ShowcaseWebSocketsChatOperationRequest] = []
    private var cancellationCount = 0

    var requests: [ShowcaseWebSocketsChatOperationRequest] {
        lock.withLock { requestValues }
    }

    var cancellations: Int {
        lock.withLock { cancellationCount }
    }

    func record(_ request: ShowcaseWebSocketsChatOperationRequest) {
        lock.withLock { requestValues.append(request) }
    }

    func recordCancellation() {
        lock.withLock { cancellationCount += 1 }
    }
}

/// What a WebSocket client received.
enum ChatEvent: Equatable {
    case text(String)
    case closed(WebSocketErrorCode?)
}

/// A WebSocket client of the sample chat.
final class ChatClient: @unchecked Sendable {
    private let lock = NSLock()
    private var events: [ChatEvent] = []
    private var pingCount = 0
    private var openSocket: WebSocket?

    var attachedSocket: WebSocket? {
        lock.withLock { openSocket }
    }

    var socket: WebSocket {
        get throws {
            try #require(attachedSocket)
        }
    }

    var pings: Int {
        lock.withLock { pingCount }
    }

    func attach(_ socket: WebSocket) {
        lock.withLock { openSocket = socket }
        socket.onText { _, text in
            self.lock.withLock { self.events.append(.text(text)) }
        }
        socket.onPing { _, _ in
            self.lock.withLock { self.pingCount += 1 }
        }
        socket.onClose.whenComplete { _ in
            self.lock.withLock { self.events.append(.closed(socket.closeCode)) }
        }
    }

    func send(_ text: String) async throws {
        try await socket.send(text)
    }

    /// The next event, or `nil` when none arrives within `seconds`.
    func next(within seconds: Double = 5) async -> ChatEvent? {
        await eventually(within: seconds) {
            lock.withLock { events.isEmpty ? nil : events.removeFirst() }
        }
    }

    /// The next text message as a JSON object.
    func nextMessage() async throws -> [String: Any] {
        let event = await next()
        guard case let .text(text) = event else {
            Issue.record("Expected a text message, got \(String(describing: event))")
            return [:]
        }
        return try json(text)
    }

    /// The close code, after skipping any message received before the close.
    func closeCode() async -> WebSocketErrorCode? {
        while let event = await next() {
            if case let .closed(code) = event {
                return code
            }
        }
        Issue.record("The channel did not close")
        return nil
    }
}

/// A request over raw TCP, to read the handshake response and to drop the connection without a close frame.
final class RawConnection: @unchecked Sendable {
    let channel: any Channel
    private let lock = NSLock()
    private var received: [UInt8] = []

    private init(channel: any Channel) {
        self.channel = channel
    }

    static func open(port: Int, path: String, headers: [(String, String)]) async throws -> RawConnection {
        let collector = Collector()
        let channel = try await ClientBootstrap(group: MultiThreadedEventLoopGroup.singleton)
            .channelInitializer { channel in
                channel.eventLoop.makeCompletedFuture {
                    try channel.pipeline.syncOperations.addHandler(collector.handler())
                }
            }
            .connect(host: "127.0.0.1", port: port)
            .get()
        let connection = RawConnection(channel: channel)
        collector.connection = connection
        let headerLines = ([("Host", "127.0.0.1:\(port)")] + headers).map { "\($0.0): \($0.1)\r\n" }.joined()
        try await channel.writeAndFlush(ByteBuffer(string: "GET \(path) HTTP/1.1\r\n\(headerLines)\r\n"))
        return connection
    }

    /// The status and headers of the handshake response.
    func responseHead() async throws -> (status: Int, headers: [String: String]) {
        let head = await eventually(within: 5) { () -> String? in
            let bytes = lock.withLock { received }
            return Self.headLength(bytes).flatMap { String(bytes: bytes[..<$0], encoding: .utf8) }
        }
        let lines = try #require(head).components(separatedBy: "\r\n")
        let status = try #require(Int(lines[0].split(separator: " ")[1]))
        var headers: [String: String] = [:]
        for line in lines.dropFirst() {
            let parts = line.split(separator: ":", maxSplits: 1).map { $0.trimmingCharacters(in: .whitespaces) }
            headers[parts[0].lowercased()] = parts[1]
        }
        return (status, headers)
    }

    /// The bytes received after the handshake response.
    var frames: [UInt8] {
        let bytes = lock.withLock { received }
        return Self.headLength(bytes).map { Array(bytes[($0 + 4)...]) } ?? []
    }

    /// The length of the response head, before the blank line that ends it.
    private static func headLength(_ bytes: [UInt8]) -> Int? {
        let end = Array("\r\n\r\n".utf8)
        guard bytes.count >= end.count else {
            return nil
        }
        return (0 ... bytes.count - end.count).first { Array(bytes[$0 ..< $0 + end.count]) == end }
    }

    /// Whether the server closed the connection within `seconds`.
    func isClosed(within seconds: Double) async -> Bool {
        await eventually(within: seconds) { channel.isActive ? nil : true } ?? false
    }

    fileprivate func append(_ bytes: [UInt8]) {
        lock.withLock { received += bytes }
    }

    private final class Collector: @unchecked Sendable {
        var connection: RawConnection?
        private var pending: [UInt8] = []
        private let lock = NSLock()

        func handler() -> Handler {
            Handler(collector: self)
        }

        func append(_ bytes: [UInt8]) {
            lock.withLock {
                if let connection {
                    connection.append(pending + bytes)
                    pending = []
                } else {
                    pending += bytes
                }
            }
        }

        final class Handler: ChannelInboundHandler {
            typealias InboundIn = ByteBuffer
            let collector: Collector

            init(collector: Collector) {
                self.collector = collector
            }

            func channelRead(context _: ChannelHandlerContext, data: NIOAny) {
                var buffer = unwrapInboundIn(data)
                collector.append(buffer.readBytes(length: buffer.readableBytes) ?? [])
            }
        }
    }
}

/// Polls `probe` until it returns a value or `seconds` elapse.
func eventually<Value>(within seconds: Double, _ probe: () -> Value?) async -> Value? {
    let deadline = Date().addingTimeInterval(seconds)
    while Date() < deadline {
        if let value = probe() {
            return value
        }
        try? await Task.sleep(nanoseconds: 10_000_000)
    }
    return probe()
}

func json(_ text: String) throws -> [String: Any] {
    try #require(JSONSerialization.jsonObject(with: Data(text.utf8)) as? [String: Any])
}

/// The unpadded base64url form used by `roundtrip.header.<name>.<value>` subprotocol entries.
func base64URL(_ text: String) -> String {
    Data(text.utf8).base64EncodedString()
        .replacingOccurrences(of: "+", with: "-")
        .replacingOccurrences(of: "/", with: "_")
        .replacingOccurrences(of: "=", with: "")
}

/// Serves the showcase chat with `service`, the sample service by default, on a random port.
func withChatServer(
    configuration: GeneratedMessageChannelConfiguration = GeneratedMessageChannelConfiguration(),
    service: (any ShowcaseWebSocketsService)? = nil,
    configure: (Application) throws -> Void = { _ in },
    _ body: (ChatServer) async throws -> Void,
) async throws {
    let app = try await Application.make(.testing)
    let recorder = ChatRecorder()
    let connections = OpenConnections()
    do {
        app.generatedMessageChannels = configuration
        let sample = ShowcaseWebSocketsSampleService(onRequest: recorder.record, onCancel: recorder.recordCancellation)
        try ShowcaseWebSocketsController(service: service ?? sample, security: SampleSecurityMiddleware()).register(routes: app)
        try configure(app)
        try await app.server.start(address: .hostname("127.0.0.1", port: 0))
        let port = try #require(app.http.server.shared.localAddress?.port)
        try await body(ChatServer(port: port, recorder: recorder, connections: connections))
    } catch {
        await connections.closeAll()
        await app.server.shutdown()
        try? await app.asyncShutdown()
        throw error
    }
    await connections.closeAll()
    await app.server.shutdown()
    try await app.asyncShutdown()
}
