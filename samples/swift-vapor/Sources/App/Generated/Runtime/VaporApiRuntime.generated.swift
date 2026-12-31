// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

/// Codes JSON with the coders registered in `ContentConfiguration`, for bodies, events and channel messages.
/// Their `.iso8601` date strategies, Vapor's default, get milliseconds. Other date strategies are kept.
enum GeneratedJSONCoding {
    /// The value to give to the registered encoder.
    static func wireValue(_ value: some Encodable) throws -> GeneratedJSONWireValue {
        try GeneratedJSONWireValue(value, encoder: ContentConfiguration.global.requireEncoder(for: .json) as? JSONEncoder)
    }
    static func text(of value: some Encodable) throws -> String {
        var buffer = ByteBuffer()
        var headers = HTTPHeaders()
        try ContentConfiguration.global.requireEncoder(for: .json).encode(wireValue(value), to: &buffer, headers: &headers)
        return String(buffer: buffer)
    }
    /// The registered decoder. On some platforms `.iso8601` refuses or drops a fraction, so it is replaced.
    static func decoder() throws -> any ContentDecoder {
        let registered = try ContentConfiguration.global.requireDecoder(for: .json)
        guard let json = registered as? JSONDecoder, type(of: json) == JSONDecoder.self,
              case .iso8601 = json.dateDecodingStrategy else {
            return registered
        }
        let decoder = JSONDecoder()
        decoder.dataDecodingStrategy = json.dataDecodingStrategy
        decoder.keyDecodingStrategy = json.keyDecodingStrategy
        decoder.nonConformingFloatDecodingStrategy = json.nonConformingFloatDecodingStrategy
        decoder.allowsJSON5 = json.allowsJSON5
        decoder.assumesTopLevelDictionary = json.assumesTopLevelDictionary
        decoder.userInfo = json.userInfo
        decoder.dateDecodingStrategy = .custom { decoder in
            let container = try decoder.singleValueContainer()
            guard let date = try GeneratedRequestValueParser.parseDateTime(container.decode(String.self)) else {
                throw DecodingError.dataCorruptedError(in: container, debugDescription: "Expected an ISO 8601 date")
            }
            return date
        }
        return decoder
    }
}

/// A value written as every generated target writes JSON: UUIDs in lower case, and dates with milliseconds.
struct GeneratedJSONWireValue: Encodable {
    private let value: any Encodable
    private let writesMilliseconds: Bool

    /// - parameter encoder: The encoder that writes the value. Dates get milliseconds when its strategy is
    ///   `.iso8601`, which drops them. Any other strategy is kept.
    init(_ value: some Encodable, encoder: JSONEncoder?) {
        let writesMilliseconds = if case .iso8601 = encoder?.dateEncodingStrategy {
            true
        } else {
            false
        }
        self.init(value, writesMilliseconds: writesMilliseconds)
    }

    fileprivate init(_ value: some Encodable, writesMilliseconds: Bool) {
        self.value = value
        self.writesMilliseconds = writesMilliseconds
    }

    func encode(to encoder: any Encoder) throws {
        switch value {
            case let uuid as UUID:
                try uuid.uuidString.lowercased().encode(to: encoder)
            case let date as Date where writesMilliseconds:
                try Self.text(of: date).encode(to: encoder)
            case is String, is Bool, is any BinaryInteger, is any BinaryFloatingPoint, is Date, is Data, is URL, is Decimal:
                // The encoder has its own form for these types, and applies it in a container only.
                var container = encoder.singleValueContainer()
                try container.encode(value)
            case let dictionary as any GeneratedJSONWireValueStringKeyedDictionary:
                // The encoder leaves the keys of a dictionary as they are, but converts the keys of a type.
                var container = encoder.singleValueContainer()
                try container.encode(dictionary.wireValues(writesMilliseconds: writesMilliseconds))
            default:
                try value.encode(to: GeneratedJSONWireValueEncoder(base: encoder, writesMilliseconds: writesMilliseconds))
        }
    }

    /// The date in ISO 8601 form in GMT with milliseconds, such as `2025-01-31T14:30:00.250Z`.
    static func text(of date: Date) -> String {
        let style = Date.ISO8601FormatStyle()
        // Rounded first: formatting a `Double` can turn `.123` into `.122`.
        guard let milliseconds = Int64(exactly: (date.timeIntervalSince1970 * 1000).rounded()) else {
            return style.format(date)
        }
        let fraction = (milliseconds % 1000 + 1000) % 1000
        let wholeSeconds = Date(timeIntervalSince1970: TimeInterval((milliseconds - fraction) / 1000))
        let text = style.format(wholeSeconds)
        return "\(text.dropLast()).\(String(1000 + fraction).dropFirst())Z"
    }
}

private protocol GeneratedJSONWireValueStringKeyedDictionary {
    func wireValues(writesMilliseconds: Bool) -> [String: GeneratedJSONWireValue]
}

extension Dictionary: GeneratedJSONWireValueStringKeyedDictionary where Key == String, Value: Encodable {
    fileprivate func wireValues(writesMilliseconds: Bool) -> [String: GeneratedJSONWireValue] {
        mapValues {
            GeneratedJSONWireValue($0, writesMilliseconds: writesMilliseconds)
        }
    }
}

/// Wraps every value that a type encodes, primitives included, in `GeneratedJSONWireValue`.
private struct GeneratedJSONWireValueEncoder: Encoder {
    let base: any Encoder
    let writesMilliseconds: Bool

    var codingPath: [any CodingKey] {
        base.codingPath
    }

    var userInfo: [CodingUserInfoKey: Any] {
        base.userInfo
    }

    func container<Key: CodingKey>(keyedBy type: Key.Type) -> KeyedEncodingContainer<Key> {
        KeyedEncodingContainer(Keyed(base: base.container(keyedBy: type), writesMilliseconds: writesMilliseconds))
    }

    func unkeyedContainer() -> any UnkeyedEncodingContainer {
        Unkeyed(base: base.unkeyedContainer(), writesMilliseconds: writesMilliseconds)
    }

    func singleValueContainer() -> any SingleValueEncodingContainer {
        SingleValue(base: base.singleValueContainer(), writesMilliseconds: writesMilliseconds)
    }

    private struct Keyed<Key: CodingKey>: KeyedEncodingContainerProtocol {
        var base: KeyedEncodingContainer<Key>
        let writesMilliseconds: Bool

        var codingPath: [any CodingKey] {
            base.codingPath
        }

        mutating func encodeNil(forKey key: Key) throws {
            try base.encodeNil(forKey: key)
        }

        mutating func encode(_ value: some Encodable, forKey key: Key) throws {
            try base.encode(GeneratedJSONWireValue(value, writesMilliseconds: writesMilliseconds), forKey: key)
        }

        mutating func nestedContainer<NestedKey: CodingKey>(keyedBy type: NestedKey.Type, forKey key: Key) -> KeyedEncodingContainer<NestedKey> {
            KeyedEncodingContainer(Keyed<NestedKey>(base: base.nestedContainer(keyedBy: type, forKey: key), writesMilliseconds: writesMilliseconds))
        }

        mutating func nestedUnkeyedContainer(forKey key: Key) -> any UnkeyedEncodingContainer {
            Unkeyed(base: base.nestedUnkeyedContainer(forKey: key), writesMilliseconds: writesMilliseconds)
        }

        mutating func superEncoder() -> any Encoder {
            GeneratedJSONWireValueEncoder(base: base.superEncoder(), writesMilliseconds: writesMilliseconds)
        }

        mutating func superEncoder(forKey key: Key) -> any Encoder {
            GeneratedJSONWireValueEncoder(base: base.superEncoder(forKey: key), writesMilliseconds: writesMilliseconds)
        }
    }

    private struct Unkeyed: UnkeyedEncodingContainer {
        var base: any UnkeyedEncodingContainer
        let writesMilliseconds: Bool

        var codingPath: [any CodingKey] {
            base.codingPath
        }

        var count: Int {
            base.count
        }

        mutating func encodeNil() throws {
            try base.encodeNil()
        }

        mutating func encode(_ value: some Encodable) throws {
            try base.encode(GeneratedJSONWireValue(value, writesMilliseconds: writesMilliseconds))
        }

        mutating func nestedContainer<NestedKey: CodingKey>(keyedBy type: NestedKey.Type) -> KeyedEncodingContainer<NestedKey> {
            KeyedEncodingContainer(Keyed(base: base.nestedContainer(keyedBy: type), writesMilliseconds: writesMilliseconds))
        }

        mutating func nestedUnkeyedContainer() -> any UnkeyedEncodingContainer {
            Unkeyed(base: base.nestedUnkeyedContainer(), writesMilliseconds: writesMilliseconds)
        }

        mutating func superEncoder() -> any Encoder {
            GeneratedJSONWireValueEncoder(base: base.superEncoder(), writesMilliseconds: writesMilliseconds)
        }
    }

    private struct SingleValue: SingleValueEncodingContainer {
        var base: any SingleValueEncodingContainer
        let writesMilliseconds: Bool

        var codingPath: [any CodingKey] {
            base.codingPath
        }

        mutating func encodeNil() throws {
            try base.encodeNil()
        }

        mutating func encode(_ value: some Encodable) throws {
            try base.encode(GeneratedJSONWireValue(value, writesMilliseconds: writesMilliseconds))
        }
    }
}

public struct GeneratedResponse<Value> {
    public var status: HTTPResponseStatus
    public var headers: HTTPHeaders
    public var value: Value?
    public init(status: HTTPResponseStatus = .ok, headers: HTTPHeaders = HTTPHeaders(), value: Value) {
        self.status = status
        self.headers = headers
        self.value = value
    }
    public init(status: HTTPResponseStatus, headers: HTTPHeaders = HTTPHeaders()) {
        self.status = status
        self.headers = headers
        value = nil
    }
}

extension GeneratedResponse: Sendable where Value: Sendable {
}

public enum GeneratedResponseEncoder {
    public static func empty(_ response: GeneratedResponse<Void>, validStatusCodes: [Int]) throws -> Response {
        try validateStatus(response.status, validStatusCodes: validStatusCodes)
        return Response(status: response.status, headers: response.headers)
    }
    public static func json<Value: Encodable>(_ response: GeneratedResponse<Value>, validStatusCodes: [Int]) throws -> Response {
        try validateStatus(response.status, validStatusCodes: validStatusCodes)
        guard isBodyAllowed(for: response.status) else {
            return Response(status: response.status, headers: response.headers)
        }
        guard let value = response.value else {
            throw Abort(.internalServerError, reason: "Missing response value")
        }
        let vaporResponse = Response(status: response.status, headers: response.headers)
        try vaporResponse.content.encode(GeneratedJSONCoding.wireValue(value), as: .json)
        return vaporResponse
    }
    public static func binary(_ response: GeneratedResponse<Data>, contentType: String, validStatusCodes: [Int]) throws -> Response {
        try validateStatus(response.status, validStatusCodes: validStatusCodes)
        guard isBodyAllowed(for: response.status) else {
            return Response(status: response.status, headers: response.headers)
        }
        guard let value = response.value else {
            throw Abort(.internalServerError, reason: "Missing response value")
        }
        var headers = response.headers
        if contentType.hasSuffix("/*") {
            // The service chooses the concrete type of a wildcard.
            guard let concrete = headers.contentType, concrete.type != "*", concrete.subType != "*",
                  GeneratedBodyReader.isContentType(concrete.serialize(), coveredBy: contentType) else {
                throw Abort(.internalServerError, reason: "Expected a response Content-Type covered by \(contentType)")
            }
        } else {
            headers.replaceOrAdd(name: .contentType, value: contentType)
        }
        return Response(status: response.status, headers: headers, body: .init(data: value))
    }
    public static func eventStream<Event: GeneratedServerSentEventConvertible>(
        _ response: GeneratedResponse<AsyncThrowingStream<Event, any Error>>,
        request: Request,
        validStatusCodes: [Int]
    ) throws -> Response {
        try validateStatus(response.status, validStatusCodes: validStatusCodes)
        guard let events = response.value else {
            throw Abort(.internalServerError, reason: "Missing response value")
        }
        var headers = response.headers
        headers.replaceOrAdd(name: .contentType, value: "text/event-stream")
        headers.replaceOrAdd(name: .cacheControl, value: "no-cache")
        headers.replaceOrAdd(name: "X-Accel-Buffering", value: "no")
        let writer = GeneratedEventStreamWriter(
            events: events,
            keepAliveInterval: request.application.generatedEventStreams.keepAliveInterval
        )
        return Response(status: response.status, headers: headers, body: .init(managedAsyncStream: writer.write))
    }
    private static func validateStatus(_ status: HTTPResponseStatus, validStatusCodes: [Int]) throws {
        guard validStatusCodes.contains(Int(status.code)) else {
            throw Abort(.internalServerError, reason: "Unexpected response status: \(status.code)")
        }
    }
    private static func isBodyAllowed(for status: HTTPResponseStatus) -> Bool {
        !(100 ..< 200 ~= Int(status.code) || [204, 205, 304].contains(Int(status.code)))
    }
}

/// One server-sent event, validated and ready to write.
public struct GeneratedServerSentEvent: Sendable, Equatable {
    public var name: String
    public var data: String
    public var id: String?
    public init(name: String) {
        self.name = name
        data = ""
        id = nil
    }
    /// Encodes the data with the JSON encoder Vapor uses for JSON responses.
    public init(name: String, data: some Encodable) throws {
        self.name = name
        self.data = try GeneratedJSONCoding.text(of: data)
        id = nil
    }
    /// The event's frame: `event:`, then `id:` when set, then one `data:` line per data line.
    public func frame() throws -> String {
        var frame = "event: \(name)\n"
        if let id {
            guard !id.unicodeScalars.contains(where: { $0 == "\r" || $0 == "\n" || $0 == "\0"
                }) else {
                throw Abort(.internalServerError, reason: "Invalid server-sent event id")
            }
            frame += "id: \(id)\n"
        }
        for line in data.split(omittingEmptySubsequences: false, whereSeparator: { $0 == "\r" || $0 == "\n" || $0 == "\r\n"
            }) {
            frame += line.isEmpty ? "data:\n" : "data: \(line)\n"
        }
        return frame + "\n"
    }
}

public protocol GeneratedServerSentEventConvertible: Sendable {
    func generatedServerSentEvent() throws -> GeneratedServerSentEvent
}

/// An event of a resumable stream, with the id clients send back as `Last-Event-ID`.
public struct StreamMessage<Event> {
    public var event: Event
    public var id: String?
    public init(_ event: Event, id: String? = nil) {
        self.event = event
        self.id = id
    }
}

extension StreamMessage: Sendable where Event: Sendable {
}

extension StreamMessage: GeneratedServerSentEventConvertible where Event: GeneratedServerSentEventConvertible {
    public func generatedServerSentEvent() throws -> GeneratedServerSentEvent {
        var serverSentEvent = try event.generatedServerSentEvent()
        serverSentEvent.id = id
        return serverSentEvent
    }
}

/// Runtime settings of generated event-stream routes. Set them with `app.generatedEventStreams`.
public struct GeneratedEventStreamConfiguration: Sendable {
    /// How often, in seconds, an idle stream sends a `: keep-alive` comment. Must be positive.
    public var keepAliveInterval: TimeInterval
    public init(keepAliveInterval: TimeInterval = 15) {
        precondition(keepAliveInterval > 0, "The keep-alive interval must be positive")
        self.keepAliveInterval = keepAliveInterval
    }
}

public extension Application {
    var generatedEventStreams: GeneratedEventStreamConfiguration {
        get {
            storage[GeneratedEventStreamConfigurationKey.self] ?? GeneratedEventStreamConfiguration()
        }
        set {
            storage[GeneratedEventStreamConfigurationKey.self] = newValue
        }
    }
    private struct GeneratedEventStreamConfigurationKey: StorageKey {
        typealias Value = GeneratedEventStreamConfiguration
    }
}

/// Writes a handler's events as server-sent events, with keep-alive comments while idle.
/// A failed write, a handler error or an invalid event aborts the connection and cancels the events.
struct GeneratedEventStreamWriter<Event: GeneratedServerSentEventConvertible>: Sendable {
    let events: AsyncThrowingStream<Event, any Error>
    let keepAliveInterval: TimeInterval
    private let started = Started()
    init(events: AsyncThrowingStream<Event, any Error>, keepAliveInterval: TimeInterval) {
        self.events = events
        self.keepAliveInterval = keepAliveInterval
    }
    @Sendable func write(to writer: any AsyncBodyStreamWriter) async throws {
        // Vapor calls the body again with a failing writer after an aborted stream: write only once.
        guard started.start() else {
            return
        }
        try await withThrowingTaskGroup(of: Void.self) { group in
            group.addTask {
                for try await event in events {
                    try await writer.write(.buffer(ByteBuffer(string: event.generatedServerSentEvent().frame())))
                }
            }
            group.addTask {
                while true {
                    try await Task.sleep(nanoseconds: UInt64(keepAliveInterval * 1_000_000_000))
                    try await writer.write(.buffer(ByteBuffer(string: ": keep-alive\n\n")))
                }
            }
            _ = try await group.next()
            group.cancelAll()
        }
    }
    // The flag is only read and written under the lock.
    private final class Started: @unchecked Sendable {
        private let startLock = NSLock()
        private var isStarted = false
        func start() -> Bool {
            startLock.lock()
            defer {
                startLock.unlock()
            }
            guard !isStarted else {
                return false
            }
            isStarted = true
            return true
        }
    }
}

/// Runtime settings of generated message-channel routes. Set them with `app.generatedMessageChannels`.
public struct GeneratedMessageChannelConfiguration: Sendable {
    /// How often, in seconds, the server pings a channel. A channel that has not answered
    /// the previous ping is terminated. Must be positive.
    public var pingInterval: TimeInterval
    /// The largest client message, in bytes. A larger one closes the channel with `1009`. Must be positive.
    public var maxMessageSize: Int
    /// How many client messages wait for the handler. One more closes the channel with `1008`. Must be positive.
    public var incomingBufferSize: Int
    public init(pingInterval: TimeInterval = 15, maxMessageSize: Int = 1 << 20, incomingBufferSize: Int = 64) {
        precondition(pingInterval > 0, "The ping interval must be positive")
        precondition(maxMessageSize > 0, "The maximum message size must be positive")
        precondition(incomingBufferSize > 0, "The incoming buffer size must be positive")
        self.pingInterval = pingInterval
        self.maxMessageSize = maxMessageSize
        self.incomingBufferSize = incomingBufferSize
    }
}

public extension Application {
    var generatedMessageChannels: GeneratedMessageChannelConfiguration {
        get {
            storage[GeneratedMessageChannelConfigurationKey.self] ?? GeneratedMessageChannelConfiguration()
        }
        set {
            storage[GeneratedMessageChannelConfigurationKey.self] = newValue
        }
    }
    private struct GeneratedMessageChannelConfigurationKey: StorageKey {
        typealias Value = GeneratedMessageChannelConfiguration
    }
}

/// A client message of a message channel, decoded from its JSON text frame.
public protocol GeneratedClientChannelMessage: Sendable {
    /// Decodes a frame, or returns `nil` for a message type the channel does not declare.
    /// Throws when the frame is malformed or the data of a declared message does not decode.
    init?(generatedChannelFrame frame: String) throws
}

/// A server message of a message channel, encoded as its JSON text frame.
public protocol GeneratedServerChannelMessage: Sendable {
    /// Encodes the message. Throws when its data does not encode.
    func generatedChannelFrame() throws -> String
}

/// Encodes and decodes the JSON text frames of message channels, `{"type": "<wire name>", "data": <data>}`,
/// with the JSON coders Vapor uses for request and response bodies.
public enum GeneratedChannelFrame {
    /// Encodes a message without data.
    public static func encode(type: String) throws -> String {
        try GeneratedJSONCoding.text(of: Envelope<Bool>(type: type, data: nil))
    }
    /// Encodes a message and its data.
    public static func encode(type: String, data: some Encodable) throws -> String {
        try GeneratedJSONCoding.text(of: Envelope(type: type, data: data))
    }
    /// The wire name of a frame. Throws when the frame is not a JSON object with a string `type`.
    public static func type(of frame: String) throws -> String {
        try decode(TypeField.self, from: frame).type
    }
    /// Decodes the data of a frame. Throws when the frame has no `data` or it does not decode.
    public static func data<Value: Decodable>(of frame: String, as _: Value.Type) throws -> Value {
        try decode(DataField<Value>.self, from: frame).data
    }
    private static func decode<Value: Decodable>(_ type: Value.Type, from frame: String) throws -> Value {
        try GeneratedJSONCoding.decoder().decode(type, from: ByteBuffer(string: frame), headers: HTTPHeaders())
    }
    /// Omits `data` when it is `nil`.
    private struct Envelope<Value: Encodable>: Encodable {
        let type: String
        let data: Value?
    }
    private struct TypeField: Decodable {
        let type: String
    }
    private struct DataField<Value: Decodable>: Decodable {
        let data: Value
    }
}

/// Ends the client messages of a channel that closed with a code other than `1000`.
public struct GeneratedMessageChannelClosed: Error, Sendable, Equatable {
    /// The close code, `1006` when the connection dropped without a close frame.
    public var code: Int
    public init(code: Int) {
        self.code = code
    }
}

/// Serves a message-channel operation over a WebSocket. It reads headers carried as subprotocols
/// before security and parameters run, buffers the client messages for the handler, and writes
/// the handler's server messages once the request is upgraded.
public struct GeneratedMessageChannel<
    ClientMessage: GeneratedClientChannelMessage,
    ServerMessage: GeneratedServerChannelMessage
>: Sendable {
    /// The client messages, in the order received. They end when the channel closes: normally on `1000`,
    /// with ``GeneratedMessageChannelClosed`` otherwise.
    public let clientMessages: AsyncThrowingStream<ClientMessage, any Error>
    private let continuation: AsyncThrowingStream<ClientMessage, any Error>.Continuation
    private let request: Request
    private let configuration: GeneratedMessageChannelConfiguration
    private static var subprotocol: String {
        "roundtrip"
    }
    private static var headerEntryPrefix: String {
        "roundtrip.header."
    }
    /// Whether browsers or proxies set the header and servers trust it, so that a page must not choose it
    /// through a subprotocol entry.
    private static func isReserved(header name: String) -> Bool {
        let name = name.lowercased()
        return ["cf-connecting-ip", "connection", "content-length", "cookie", "expect", "forwarded", "host", "keep-alive", "origin", "referer", "te", "trailer", "transfer-encoding", "true-client-ip", "upgrade", "via", "x-client-ip", "x-cluster-client-ip", "x-real-ip"].contains(name)
            || ["proxy-", "sec-", "x-forwarded-"].contains(where: name.hasPrefix)
    }
    /// Validates the handshake and adds the headers carried as `roundtrip.header.<name>.<value>` subprotocol
    /// entries to the request, unless the header is reserved or the request carries one with the same name.
    /// A request without `Upgrade: websocket` gets `426 Upgrade Required`, and a malformed handshake `400`.
    public init(request: Request) throws {
        guard request.headers[canonicalForm: "Upgrade"].contains(where: { $0.lowercased() == "websocket"
            }) else {
            throw Abort(.upgradeRequired, headers: ["Upgrade": "websocket"], reason: "Expected a WebSocket handshake")
        }
        guard Self.isWebSocketHandshake(request.headers) else {
            throw Abort(.badRequest, reason: "Invalid WebSocket handshake")
        }
        let carried = Self.subprotocols(request.headers).compactMap(Self.header(entry:))
        for (name, value) in carried where !Self.isReserved(header: name) && !request.headers.contains(name: name) {
            request.headers.add(name: name, value: value)
        }
        self.request = request
        configuration = request.application.generatedMessageChannels
        (clientMessages, continuation) = AsyncThrowingStream.makeStream(
            of: ClientMessage.self,
            bufferingPolicy: .bufferingOldest(configuration.incomingBufferSize)
        )
    }
    /// Upgrades the request, selecting the `roundtrip` subprotocol when the client offers it, then writes
    /// the server messages. The channel closes with `1000` when they finish and `1011` when they throw or
    /// one does not encode. The client closing or disconnecting cancels them.
    public func upgrade(serverMessages: AsyncThrowingStream<ServerMessage, any Error>) -> Response {
        let responseHeaders: HTTPHeaders = Self.subprotocols(request.headers).contains(Self.subprotocol)
            ? ["Sec-WebSocket-Protocol": Self.subprotocol]
            : [:]
        let continuation = continuation
        let configuration = configuration
        return request.webSocket(
            maxFrameSize: WebSocketMaxFrameSize(integerLiteral: configuration.maxMessageSize),
            shouldUpgrade: { request in
                request.eventLoop.makeSucceededFuture(responseHeaders)
            },
            onUpgrade: { _, socket in
                Self.serve(socket, serverMessages: serverMessages, continuation: continuation, configuration: configuration)
            }
        )
    }
    /// Runs on the event loop as soon as the socket opens, before it reads any message.
    /// The first close code wins, so each handler closes the socket before it ends the client messages:
    /// ending them can finish the server messages, whose writer closes the socket too.
    private static func serve(
        _ socket: WebSocket,
        serverMessages: AsyncThrowingStream<ServerMessage, any Error>,
        continuation: AsyncThrowingStream<ClientMessage, any Error>.Continuation,
        configuration: GeneratedMessageChannelConfiguration
    ) {
        socket.pingInterval = .nanoseconds(Int64(configuration.pingInterval * 1_000_000_000))
        socket.onText { socket, frame in
            guard frame.utf8.count <= configuration.maxMessageSize else {
                socket.close(code: .messageTooLarge, promise: nil)
                continuation.finish(throwing: GeneratedMessageChannelClosed(code: 1009))
                return
            }
            let message: ClientMessage?
            do {
                message = try ClientMessage(generatedChannelFrame: frame)
            } catch {
                socket.close(code: .dataInconsistentWithMessage, promise: nil)
                continuation.finish(throwing: GeneratedMessageChannelClosed(code: 1007))
                return
            }
            if let message, case .dropped = continuation.yield(message) {
                socket.close(code: .policyViolation, promise: nil)
                continuation.finish(throwing: GeneratedMessageChannelClosed(code: 1008))
            }
        }
        socket.onBinary { socket, _ in
            socket.close(code: .unacceptableData, promise: nil)
            continuation.finish(throwing: GeneratedMessageChannelClosed(code: 1003))
        }
        let writer = Task {
            do {
                for try await message in serverMessages {
                    try await socket.send(message.generatedChannelFrame())
                }
                try await socket.close(code: .normalClosure)
            } catch {
                try? await socket.close(code: .unexpectedServerError)
            }
        }
        // Ends the client messages before it cancels the writer: a service that stops reading when its server
        // messages are cancelled would otherwise miss the close code.
        socket.onClose.whenComplete { _ in
            let code = closeCode(socket)
            if code == 1000 {
                continuation.finish()
            } else {
                continuation.finish(throwing: GeneratedMessageChannelClosed(code: code))
            }
            writer.cancel()
        }
    }
    private static func closeCode(_ socket: WebSocket) -> Int {
        switch socket.closeCode {
            case .none:
            1006
            case .normalClosure:
            1000
            case .goingAway:
            1001
            case .protocolError:
            1002
            case .unacceptableData:
            1003
            case .dataInconsistentWithMessage:
            1007
            case .policyViolation:
            1008
            case .messageTooLarge:
            1009
            case .missingExtension:
            1010
            case .unexpectedServerError:
            1011
            case let .unknown(code):
            Int(code)
        }
    }
    /// Checks what Vapor and NIO check before upgrading, so that a handshake they would drop is refused
    /// before the handler runs.
    private static func isWebSocketHandshake(_ headers: HTTPHeaders) -> Bool {
        headers[canonicalForm: "Connection"].contains {
            $0.lowercased() == "upgrade"
        }
            && headers["Sec-WebSocket-Version"] == ["13"]
            && headers["Sec-WebSocket-Key"].count == 1
    }
    private static func subprotocols(_ headers: HTTPHeaders) -> [String] {
        headers[canonicalForm: "Sec-WebSocket-Protocol"].map(String.init)
    }
    /// The header of a `roundtrip.header.<name>.<value>` entry, whose parts are unpadded base64url.
    private static func header(entry: String) -> (name: String, value: String)? {
        guard entry.hasPrefix(headerEntryPrefix) else {
            return nil
        }
        let parts = entry.dropFirst(headerEntryPrefix.count).split(separator: ".", omittingEmptySubsequences: false)
        guard parts.count == 2, let name = base64URLDecoded(parts[0]), !name.isEmpty, let value = base64URLDecoded(parts[1]) else {
            return nil
        }
        return (name, value)
    }
    private static func base64URLDecoded(_ text: Substring) -> String? {
        var base64 = text.replacingOccurrences(of: "-", with: "+").replacingOccurrences(of: "_", with: "/")
        base64 += String(repeating: "=", count: (4 - base64.count % 4) % 4)
        return Data(base64Encoded: base64).flatMap {
            String(data: $0, encoding: .utf8)
        }
    }
}

public protocol GeneratedSecurityMiddleware: Sendable {
    func requireAuthorization(_ request: GeneratedSecurityRequest) async throws
    func authorizeOptional(_ request: GeneratedSecurityRequest) async throws
}

public struct AllowAllGeneratedSecurityMiddleware: GeneratedSecurityMiddleware {
    public init() {
    }
    public func requireAuthorization(_: GeneratedSecurityRequest) async throws {
    }
    public func authorizeOptional(_: GeneratedSecurityRequest) async throws {
    }
}

/// The headers and cookies of a request. Security and the service both read them from here, so the values
/// security checks are the values the service receives.
public struct GeneratedRequestHeaders: Sendable {
    private let values: [String: String]
    /// The cookies by name, percent-decoded. The first of several cookies with the same name wins.
    public let cookies: [String: String]
    /// Refuses a request that repeats `Authorization`.
    public init(request: Request) throws {
        var lines: [String: [String]] = [:]
        for header in request.headers {
            lines[header.name.lowercased(), default: []].append(header.value)
        }
        guard lines["authorization", default: []].count <= 1 else {
            throw Abort(.badRequest, reason: "Repeated Authorization header")
        }
        lines["cookie"] = lines["cookie"].map {
            [$0.joined(separator: "; ")]
        }
        values = lines.mapValues {
            $0.joined(separator: ", ")
        }
        cookies = Self.cookies(from: values["cookie"] ?? "")
    }
    /// The value of a header, whatever the case of its name. The values of a repeated header are joined
    /// with a comma.
    public subscript(name: String) -> String? {
        values[name.lowercased()]
    }
    private static func cookies(from header: String) -> [String: String] {
        var cookies: [String: String] = [:]
        for pair in header.split(separator: ";") {
            let parts = pair.split(separator: "=", maxSplits: 1, omittingEmptySubsequences: false)
                .map {
                $0.trimmingCharacters(in: .whitespaces)
            }
            guard parts.count == 2, cookies[parts[0]] == nil else {
                continue
            }
            var value = parts[1]
            if value.count >= 2, value.hasPrefix("\""), value.hasSuffix("\"") {
                value = String(value.dropFirst().dropLast())
            }
            cookies[parts[0]] = value.removingPercentEncoding ?? value
        }
        return cookies
    }
}

/// The query parameters of a request, by their exact names. `Request.query` would read `filter[name]` as a
/// `name` nested in `filter`.
struct GeneratedRequestQuery {
    private var encodedValues: [String: [String]] = [:]
    init(request: Request) throws {
        let query = request.url.query ?? ""
        try GeneratedRequestEncoding.validate(query)
        for pair in query.split(separator: "&") {
            let parts = pair.split(separator: "=", maxSplits: 1, omittingEmptySubsequences: false).map(String.init)
            if let name = Self.decode(parts[0]) {
                encodedValues[name, default: []].append(parts.count == 2 ? parts[1] : "")
            }
        }
    }
    /// The value of a parameter. The values of a repeated parameter are joined with a comma.
    func value(_ name: String) throws -> String? {
        try encodedValues[name]?.map { encoded in
            guard let value = Self.decode(encoded) else {
                throw Abort(.badRequest, reason: "Invalid parameter: \(name)")
            }
            return value
        }
        .joined(separator: ",")
    }
    private static func decode(_ text: String) -> String? {
        text.replacingOccurrences(of: "+", with: " ").removingPercentEncoding
    }
}

/// Refuses a query or a path that cannot be read any more.
///
/// Clients may leave out the percent-encoding of characters such as brackets, which Foundation then adds. On Apple
/// platforms it also encodes every percent sign of that query or path a second time, so `a%20b` becomes `a%2520b`,
/// which is also what a client sends for the text `a%20b`.
enum GeneratedRequestEncoding {
    private static let encodesTwice = URI(path: "/?%20[").query == "%2520%5B"
    /// The ASCII characters that Foundation encodes: `"`, `<`, `>`, `[`, `\`, `]`, `^`, `` ` ``, `{`, `|` and `}`.
    private static let encodedCharacters: Set<Substring> = ["22", "3C", "3E", "5B", "5C", "5D", "5E", "60", "7B", "7C", "7D"]
    static func validate(_ encoded: String) throws {
        guard encodesTwice else {
            return
        }
        var hasEncodedCharacter = false
        var hasEncodedEscape = false
        for text in encoded.components(separatedBy: "%").dropFirst() {
            let escape = text.prefix(2)
            if escape == "25" {
                let next = text.dropFirst(2).prefix(2)
                if next.count == 2, next.allSatisfy(\.isHexDigit) {
                    hasEncodedEscape = true
                } else {
                    hasEncodedCharacter = true
                }
            } else if encodedCharacters.contains(escape) || "89ABCDEF".contains(escape.prefix(1)) {
                hasEncodedCharacter = true
            } else {
                // Foundation never encodes this character, so the client did, and nothing is encoded twice.
                return
            }
        }
        guard !hasEncodedCharacter || !hasEncodedEscape else {
            throw Abort(.badRequest, reason: "Percent-encode every reserved character of the request target")
        }
    }
}

public struct GeneratedSecurityRequest: Sendable {
    public var operationID: String
    public var method: String
    public var path: String
    public var headers: GeneratedRequestHeaders
    public var cookies: [String: String] {
        headers.cookies
    }
    public init(request: Request, headers: GeneratedRequestHeaders, operationID: String) {
        self.operationID = operationID
        method = request.method.rawValue
        path = request.url.path
        self.headers = headers
    }
}

/// The largest request bodies that generated routes accept. Set them with `app.generatedBodyLimits`.
public struct GeneratedBodyLimits: Sendable {
    /// The limit of JSON bodies.
    public var json: ByteCount
    /// The limit of binary, file and multipart bodies.
    public var upload: ByteCount
    public init(json: ByteCount = "1mb", upload: ByteCount = "20mb") {
        self.json = json
        self.upload = upload
    }
}

public extension Application {
    var generatedBodyLimits: GeneratedBodyLimits {
        get {
            storage[GeneratedBodyLimitsKey.self] ?? GeneratedBodyLimits()
        }
        set {
            storage[GeneratedBodyLimitsKey.self] = newValue
        }
    }
    private struct GeneratedBodyLimitsKey: StorageKey {
        typealias Value = GeneratedBodyLimits
    }
}

public enum GeneratedBodyReader {
    /// Reads the whole body into memory, or answers `413 Payload Too Large` when it is over the limit.
    static func collect(_ request: Request, limit: ByteCount) async throws {
        // Vapor refuses a body that reaches its maximum, and does not check one that arrived with the headers.
        let body = try await request.body.collect(max: max(limit.value, limit.value &+ 1)).get()
        guard body?.readableBytes ?? 0 <= limit.value else {
            throw Abort(.payloadTooLarge)
        }
    }
    /// Decodes a body sent as `application/json` or a `+json` media type with the configured JSON decoder.
    /// The client's `Content-Type` never selects the decoder.
    public static func json<Value: Decodable>(_: Value.Type, from request: Request) throws -> Value {
        try requireJSON(request.headers.contentType)
        return try request.content.decode(Value.self, using: GeneratedJSONCoding.decoder())
    }
    /// Also runs the `afterDecode` hook of an application type that conforms to `Content`.
    public static func json<Value: Content>(_: Value.Type, from request: Request) throws -> Value {
        try requireJSON(request.headers.contentType)
        var value = try request.content.decode(Value.self, using: GeneratedJSONCoding.decoder())
        try value.afterDecode()
        return value
    }
    private static func requireJSON(_ contentType: HTTPMediaType?) throws {
        let type = contentType?.type.lowercased()
        let subType = contentType?.subType.lowercased() ?? ""
        guard type == "application" && subType == "json" || subType.hasSuffix("+json") else {
            throw Abort(.unsupportedMediaType, reason: "Expected Content-Type: application/json")
        }
    }
    public static func data(from request: Request, expectedContentType: String? = nil) throws -> Data {
        try validateContentType(request.headers.first(name: .contentType), expectedContentType: expectedContentType)
        // Vapor has no body data for an empty body, which is a valid file.
        guard var buffer = request.body.data else {
            return Data()
        }
        return buffer.readData(length: buffer.readableBytes) ?? Data()
    }
    private static func validateContentType(_ value: String?, expectedContentType: String?) throws {
        guard let expectedContentType else {
            return
        }
        guard isContentType(value ?? "", coveredBy: expectedContentType) else {
            throw Abort(.unsupportedMediaType, reason: "Expected Content-Type: \(expectedContentType)")
        }
    }
    private static func withoutParameters(_ contentType: String) -> String {
        (contentType.components(separatedBy: ";").first ?? "").trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }
    /// Whether a content type is the declared one, which may be a wildcard such as `image/*`. Parameters are ignored.
    fileprivate static func isContentType(_ value: String, coveredBy declared: String) -> Bool {
        let actual = withoutParameters(value)
        let declared = withoutParameters(declared)
        return declared == "*/*" || actual == declared || declared.hasSuffix("/*") && actual.hasPrefix(declared.dropLast())
    }
}

public struct GeneratedMultipartPart: Sendable {
    public var filename: String?
    public var contentType: String?
    public var data: Data
    public init(filename: String?, contentType: String?, data: Data) {
        self.filename = filename
        self.contentType = contentType
        self.data = data
    }
    public init(part: MultipartPart) {
        var buffer = part.body
        let filename = part.filename
        self.init(
            filename: filename,
            contentType: part.contentType ?? filename.flatMap {
                File(data: part.body, filename: $0).contentType?.serialize()
            },
            data: buffer.readData(length: buffer.readableBytes) ?? Data()
        )
    }
}

/// The parts of a `multipart/form-data` request, in the order they were sent.
public struct GeneratedMultipartForm: Sendable {
    private let parts: [(name: String, part: GeneratedMultipartPart)]
    public init(request: Request) throws {
        guard let contentType = request.headers.contentType,
              contentType.type.lowercased() == "multipart", contentType.subType.lowercased() == "form-data" else {
            throw Abort(.unsupportedMediaType, reason: "Expected Content-Type: multipart/form-data")
        }
        // MultipartKit traps on an empty boundary.
        guard let boundary = contentType.parameters.first(where: { $0.key.lowercased() == "boundary"
            })?.value, !boundary.isEmpty else {
            throw Abort(.badRequest, reason: "Missing multipart boundary")
        }
        guard let body = request.body.data else {
            throw Abort(.badRequest, reason: "Missing request body")
        }
        var parts: [(name: String, part: GeneratedMultipartPart)] = []
        var part = MultipartPart(body: ByteBuffer())
        var isPartOpen = false
        let parser = MultipartParser(boundary: boundary)
        parser.onHeader = { name, value in
            isPartOpen = true
            part.headers.replaceOrAdd(name: name, value: value)
        }
        parser.onBody = { chunk in
            part.body.writeBuffer(&chunk)
        }
        parser.onPartComplete = {
            isPartOpen = false
            if let name = part.name {
                parts.append((name: name, part: GeneratedMultipartPart(part: part)))
            }
            part = MultipartPart(body: ByteBuffer())
        }
        do {
            try parser.execute(body)
        } catch {
            // MultipartKit also refuses a form without parts, whose first boundary is the closing one.
            let lines = Data("\r\n".utf8) + Data(buffer: body)
            guard let first = lines.range(of: Data("\r\n--\(boundary)".utf8)),
                  lines[first.upperBound...].starts(with: Data("--".utf8)) else {
                throw Abort(.badRequest, reason: "Invalid multipart body")
            }
            self.parts = []
            return
        }
        // The parser does not report a body that ends early, which would lose its last part.
        let closingBoundary = Data("\r\n--\(boundary)--".utf8)
        guard !isPartOpen, Data(buffer: body).range(of: closingBoundary, options: .backwards) != nil else {
            throw Abort(.badRequest, reason: "Incomplete multipart body")
        }
        self.parts = parts
    }
    public func part(_ name: String) -> GeneratedMultipartPart? {
        parts.last {
            $0.name == name
        }?.part
    }
    public func parts(_ name: String, maximum: Int = .max) throws -> [GeneratedMultipartPart] {
        let matching = parts.filter {
            $0.name == name
        } .map(\.part)
        guard matching.count <= maximum else {
            throw Abort(.badRequest, reason: "Too many multipart parts: \(name)")
        }
        return matching
    }
}

public enum GeneratedRequestValueParser {
    public static func required<T: LosslessStringConvertible>(_ value: String?, name: String, as _: T.Type) throws -> T {
        guard let value, let parsed = T(value) else {
            throw Abort(.badRequest, reason: "Missing or invalid parameter: \(name)")
        }
        return parsed
    }
    public static func optional<T: LosslessStringConvertible>(_ value: String?, name: String, as type: T.Type) throws -> T? {
        guard let value, !value.isEmpty else {
            return nil
        }
        guard let parsed = T(value) else {
            throw Abort(.badRequest, reason: "Invalid parameter: \(name)")
        }
        return parsed
    }
    public static func requiredString(_ value: String?, name: String) throws -> String {
        guard let value else {
            throw Abort(.badRequest, reason: "Missing parameter: \(name)")
        }
        return value
    }
    public static func optionalString(_ value: String?) -> String? {
        value
    }
    public static func requiredArray<T: LosslessStringConvertible>(_ value: String?, name: String, as type: T.Type) throws -> [T] {
        try split(value, name: name).map { raw in
            guard let parsed = T(raw) else {
                throw Abort(.badRequest, reason: "Invalid parameter: \(name)")
            }
            return parsed
        }
    }
    public static func optionalArray<T: LosslessStringConvertible>(_ value: String?, name: String, as type: T.Type) throws -> [T]? {
        guard let value else {
            return nil
        }
        return try requiredArray(value, name: name, as: type)
    }
    public static func requiredStringArray(_ value: String?, name: String) throws -> [String] {
        try split(value, name: name)
    }
    public static func optionalStringArray(_ value: String?) -> [String]? {
        value.map(items)
    }
    public static func requiredDate(_ value: String?, name: String) throws -> Date {
        guard let value, let parsed = parseDateTime(value) else {
            throw Abort(.badRequest, reason: "Missing or invalid date parameter: \(name)")
        }
        return parsed
    }
    public static func optionalDate(_ value: String?, name: String) throws -> Date? {
        guard let value, !value.isEmpty else {
            return nil
        }
        guard let parsed = parseDateTime(value) else {
            throw Abort(.badRequest, reason: "Invalid date parameter: \(name)")
        }
        return parsed
    }
    public static func requiredDateOnly(_ value: String?, name: String) throws -> Date {
        guard let value, let parsed = parseDateOnly(value) else {
            throw Abort(.badRequest, reason: "Missing or invalid date parameter: \(name)")
        }
        return parsed
    }
    public static func optionalDateOnly(_ value: String?, name: String) throws -> Date? {
        guard let value, !value.isEmpty else {
            return nil
        }
        guard let parsed = parseDateOnly(value) else {
            throw Abort(.badRequest, reason: "Invalid date parameter: \(name)")
        }
        return parsed
    }
    public static func requiredTime(_ value: String?, name: String) throws -> Time {
        guard let value, isValidTime(value) else {
            throw Abort(.badRequest, reason: "Missing or invalid time parameter: \(name)")
        }
        return Time(value)
    }
    public static func optionalTime(_ value: String?, name: String) throws -> Time? {
        guard let value, !value.isEmpty else {
            return nil
        }
        guard isValidTime(value) else {
            throw Abort(.badRequest, reason: "Invalid time parameter: \(name)")
        }
        return Time(value)
    }
    public static func requiredStringRawEnum<T: RawRepresentable>(_ value: String?, name: String, as type: T.Type) throws -> T where T.RawValue == String {
        guard let value, let parsed = stringRawEnum(value, as: type) else {
            throw Abort(.badRequest, reason: "Missing or invalid enum parameter: \(name)")
        }
        return parsed
    }
    public static func optionalStringRawEnum<T: RawRepresentable>(_ value: String?, name: String, as type: T.Type) throws -> T? where T.RawValue == String {
        guard let value, !value.isEmpty else {
            return nil
        }
        return try requiredStringRawEnum(value, name: name, as: type)
    }
    public static func requiredStringRawEnumArray<T: RawRepresentable>(_ value: String?, name: String, as type: T.Type) throws -> [T] where T.RawValue == String {
        try requiredStringArray(value, name: name).map { raw in
            guard let parsed = stringRawEnum(raw, as: type) else {
                throw Abort(.badRequest, reason: "Invalid enum parameter: \(name)")
            }
            return parsed
        }
    }
    /// A value the enum does not declare falls back to its `__garbage__` case when it has one.
    private static func stringRawEnum<T: RawRepresentable>(_ raw: String, as _: T.Type) -> T? where T.RawValue == String {
        T(rawValue: raw) ?? T(rawValue: "__garbage__")
    }
    public static func optionalStringRawEnumArray<T: RawRepresentable>(_ value: String?, name: String, as type: T.Type) throws -> [T]? where T.RawValue == String {
        guard let value else {
            return nil
        }
        return try requiredStringRawEnumArray(value, name: name, as: type)
    }
    public static func requiredIntRawEnum<T: RawRepresentable>(_ value: String?, name: String, as _: T.Type) throws -> T where T.RawValue == Int {
        guard let value, let intValue = Int(value), let parsed = T(rawValue: intValue) else {
            throw Abort(.badRequest, reason: "Missing or invalid enum parameter: \(name)")
        }
        return parsed
    }
    public static func optionalIntRawEnum<T: RawRepresentable>(_ value: String?, name: String, as type: T.Type) throws -> T? where T.RawValue == Int {
        guard let value, !value.isEmpty else {
            return nil
        }
        return try requiredIntRawEnum(value, name: name, as: type)
    }
    public static func requiredIntRawEnumArray<T: RawRepresentable>(_ value: String?, name: String, as type: T.Type) throws -> [T] where T.RawValue == Int {
        try requiredStringArray(value, name: name).map { raw in
            guard let rawValue = Int(raw), let parsed = T(rawValue: rawValue) else {
                throw Abort(.badRequest, reason: "Invalid enum parameter: \(name)")
            }
            return parsed
        }
    }
    public static func optionalIntRawEnumArray<T: RawRepresentable>(_ value: String?, name: String, as type: T.Type) throws -> [T]? where T.RawValue == Int {
        guard let value else {
            return nil
        }
        return try requiredIntRawEnumArray(value, name: name, as: type)
    }
    private static func split(_ value: String?, name: String) throws -> [String] {
        guard let value else {
            throw Abort(.badRequest, reason: "Missing parameter: \(name)")
        }
        return items(value)
    }
    /// The comma-separated items of an array, without the spaces and tabs around them. Empty items are ignored.
    private static func items(_ value: String) -> [String] {
        value.split(separator: ",").map {
            $0.trimmingCharacters(in: CharacterSet(charactersIn: " \t"))
        } .filter {
            !$0.isEmpty
        }
    }
    /// Whether the value is a time written as `HH:mm:ss`.
    static func isValidTime(_ value: String) -> Bool {
        guard let numbers = numbers(value, separator: ":", digits: [2, 2, 2]) else {
            return false
        }
        return numbers[0] < 24 && numbers[1] < 60 && numbers[2] < 60
    }
    /// Midnight in UTC of a day written as `yyyy-MM-dd`.
    static func parseDateOnly(_ value: String) -> Date? {
        // The formatter also reads other forms, such as 2024-2-3.
        numbers(value, separator: "-", digits: [4, 2, 2]).flatMap { _ in
            dateFormatters.dateOnly(from: value)
        }
    }
    /// The numbers of a value that has exactly the given numbers of digits between its separators.
    private static func numbers(_ value: String, separator: Character, digits: [Int]) -> [Int]? {
        let parts = value.split(separator: separator, omittingEmptySubsequences: false)
        guard parts.map({ $0.utf8.count
            }) == digits,
              parts.allSatisfy({ $0.utf8.allSatisfy { (48 ... 57).contains($0)
                }
            }) else {
            return nil
        }
        return parts.compactMap {
            Int($0)
        }
    }
    private static let dateFormatters = DateFormatters()
    /// An instant written as `yyyy-MM-ddTHH:mm:ss`, an optional fraction, and `Z` or an offset such as `+02:00`.
    static func parseDateTime(_ value: String) -> Date? {
        // The formatter also reads other forms, such as 2026-02-30T10:00:00Z, and ignores text at the end.
        var offset = value.dropFirst(19)
        if offset.first == "." {
            let end = offset.dropFirst().firstIndex {
                !("0" ... "9").contains($0)
            } ?? offset.endIndex
            guard offset[..<end].count > 1 else {
                return nil
            }
            offset = offset[end...]
        }
        guard parseDateOnly(String(value.prefix(10))) != nil,
              value.dropFirst(10).first == "T",
              isValidTime(String(value.dropFirst(11).prefix(8))),
              offset == "Z" || (offset.first == "+" || offset.first == "-") && isValidTime(offset.dropFirst() + ":00") else {
            return nil
        }
        return dateFormatters.dateTime(from: value)
    }
    // Formatter instances never escape this lock-protected cache.
    private final class DateFormatters: @unchecked Sendable {
        private let lock = NSLock()
        private let dateTimeFormatter = ISO8601DateFormatter()
        private let fractionalDateTimeFormatter: ISO8601DateFormatter = {
            let formatter = ISO8601DateFormatter()
            formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
            return formatter
        }()
        private let dateOnlyFormatter: DateFormatter = {
            let formatter = DateFormatter()
            formatter.calendar = Calendar(identifier: .iso8601)
            formatter.locale = Locale(identifier: "en_US_POSIX")
            formatter.timeZone = TimeZone(secondsFromGMT: 0)
            formatter.dateFormat = "yyyy-MM-dd"
            formatter.isLenient = false
            return formatter
        }()
        func dateTime(from value: String) -> Date? {
            lock.lock()
            defer {
                lock.unlock()
            }
            return dateTimeFormatter.date(from: value) ?? fractionalDateTimeFormatter.date(from: value)
        }
        func dateOnly(from value: String) -> Date? {
            lock.lock()
            defer {
                lock.unlock()
            }
            return dateOnlyFormatter.date(from: value)
        }
    }
}

public struct TimelessDate: Codable, Sendable, Equatable, Hashable, LosslessStringConvertible {
    public var description: String
    public init(_ description: String) {
        self.description = description
    }
    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        description = try container.decode(String.self)
        guard GeneratedRequestValueParser.parseDateOnly(description) != nil else {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "Expected yyyy-MM-dd")
        }
    }
    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(description)
    }
}

public struct Time: Codable, Sendable, Equatable, Hashable, LosslessStringConvertible {
    public var description: String
    public init(_ description: String) {
        self.description = description
    }
    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        description = try container.decode(String.self)
        guard GeneratedRequestValueParser.isValidTime(description) else {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "Expected HH:mm:ss")
        }
    }
    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(description)
    }
}

public struct LocalizedData<Value: Codable>: Codable {
    public var values: [String: Value]
    public init(values: [String: Value]) {
        self.values = values
    }
}

extension LocalizedData: Sendable where Value: Sendable {
}

public enum PatchableValue<Value: Codable>: Codable {
    case unmodified
    case null
    case value(Value)
    public var isUnmodified: Bool {
        if case .unmodified = self {
            return true
        }
        return false
    }
    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if container.decodeNil() {
            self = .null
        } else {
            self = .value(try container.decode(Value.self))
        }
    }
    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
            case .unmodified:
                try container.encodeNil()
            case .null:
                try container.encodeNil()
            case let .value(value):
                try container.encode(value)
        }
    }
}

extension PatchableValue: Sendable where Value: Sendable {
}

extension PatchableValue: Equatable where Value: Equatable {
}

extension PatchableValue: Hashable where Value: Hashable {
}

public extension KeyedDecodingContainer {
    func decodePatchable<Value: Codable>(
        _: PatchableValue<Value>.Type,
        forKey key: Key,
        acceptsNull: Bool = true
    ) throws -> PatchableValue<Value> {
        guard contains(key) else {
            return .unmodified
        }
        if acceptsNull, try decodeNil(forKey: key) {
            return .null
        }
        return .value(try decode(Value.self, forKey: key))
    }
    func decodePatchable(
        _ type: PatchableValue<Bool>.Type,
        forKey key: Key,
        fixedValue: Bool,
        acceptsNull: Bool = true
    ) throws -> PatchableValue<Bool> {
        let patch = try decodePatchable(type, forKey: key, acceptsNull: acceptsNull)
        if case let .value(value) = patch {
            try check(value, forKey: key, fixedValue: fixedValue)
        }
        return patch
    }
    func decode(_ type: Bool.Type, forKey key: Key, fixedValue: Bool) throws -> Bool {
        let value = try decode(type, forKey: key)
        try check(value, forKey: key, fixedValue: fixedValue)
        return value
    }
    func decodeIfPresent(_ type: Bool.Type, forKey key: Key, fixedValue: Bool) throws -> Bool? {
        let value = try decodeIfPresent(type, forKey: key)
        if let value {
            try check(value, forKey: key, fixedValue: fixedValue)
        }
        return value
    }
    private func check(_ value: Bool, forKey key: Key, fixedValue: Bool) throws {
        guard value == fixedValue else {
            throw DecodingError.dataCorruptedError(forKey: key, in: self, debugDescription: "Expected \(fixedValue)")
        }
    }
}

public extension KeyedEncodingContainer {
    mutating func encodePatchable<Value: Codable>(
        _ value: PatchableValue<Value>,
        forKey key: Key
    ) throws {
        switch value {
            case .unmodified:
                break
            case .null:
                try encodeNil(forKey: key)
            case let .value(value):
                try encode(value, forKey: key)
        }
    }
}

public struct PagedResults<Value: Codable>: Codable {
    public var results: [Value]
    public var next: URL?
    public var count: Int?
    public var hasNext: Bool {
        next != nil && !results.isEmpty
    }
    public init(results: [Value], next: URL? = nil, count: Int? = nil) {
        self.results = results
        self.next = next
        self.count = count
    }
}

extension PagedResults: Sendable where Value: Sendable {
}

/// Any JSON value.
public enum GeneratedJSONValue: Codable, Sendable, Hashable {
    case null
    case bool(Bool)
    case number(Decimal)
    /// A number outside the range of `Decimal`, such as `1e200`.
    case double(Double)
    case string(String)
    case array([GeneratedJSONValue])
    case object([String: GeneratedJSONValue])

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if container.decodeNil() {
            self = .null
        } else if let value = try? container.decode(Bool.self) {
            self = .bool(value)
        } else if let value = try? container.decode(Decimal.self) {
            self = .number(value)
        } else if let value = try? container.decode(Double.self) {
            self = .double(value)
        } else if let value = try? container.decode(String.self) {
            self = .string(value)
        } else if let value = try? container.decode([GeneratedJSONValue].self) {
            self = .array(value)
        } else {
            self = .object(try container.decode([String: GeneratedJSONValue].self))
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
            case .null:
                try container.encodeNil()
            case let .bool(value):
                try container.encode(value)
            case let .number(value):
                try container.encode(value)
            case let .double(value):
                try container.encode(value)
            case let .string(value):
                try container.encode(value)
            case let .array(value):
                try container.encode(value)
            case let .object(value):
                try container.encode(value)
        }
    }
}
