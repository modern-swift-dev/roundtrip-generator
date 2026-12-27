import Foundation
import GeneratorBuilder
import GeneratorModels
import SwiftSyntax
import SwiftSyntaxBuilder

/// Generates the types that message-channel operations share: `MessageChannel`, its error, the protocols
/// of the generated message enums, and the JSON text frames `{"type": "<wire name>", "data": <data>}`.
struct MessageChannelSupportGenerator {
    let imports: [ApiImport]

    static let fileName = "MessageChannels.generated.swift"

    func write(to url: URL) throws {
        try swiftCode().write(to: url.appendingPathComponent(Self.fileName))
    }

    private func swiftCode() -> any Node {
        let source = SourceFileSyntax {
            for value in (imports + ["Synchronization"]).swiftUniqueImports {
                SwiftImport(name: value.name, annotation: value.annotation).declaration
            }

            SwiftGeneratedSyntax.parse("message channel client message") {
                try ProtocolDeclSyntax(
                    """
                    // ☠️☠️☠️ This is generated code, modify at your own risk
                    /// A message the client sends on a message channel.
                    public protocol MessageChannelClientMessage: Sendable {
                        /// Encodes the message as its JSON text frame.
                        func frame(encoder: JSONEncoder) throws -> String
                    }
                    """,
                )
            }

            SwiftGeneratedSyntax.parse("message channel server message") {
                try ProtocolDeclSyntax(
                    """
                    // ☠️☠️☠️ This is generated code, modify at your own risk
                    /// A message the server sends on a message channel.
                    public protocol MessageChannelServerMessage: Sendable {
                        /// Decodes a JSON text frame, or returns `nil` for a message type the operation does not declare.
                        init?(frame: String, decoder: JSONDecoder) throws
                    }
                    """,
                )
            }

            SwiftGeneratedSyntax.parse("message channel error") {
                try StructDeclSyntax(
                    """
                    // ☠️☠️☠️ This is generated code, modify at your own risk
                    /// Ends a message channel that closed with a code other than `1000`.
                    public struct MessageChannelError: Error, Sendable {
                        /// The close code: the server's, or the one the client closed with because of the server.
                        /// `1006` when the connection failed without a close frame, and `1009` when a server message
                        /// was larger than the 1 MiB that the connection accepts.
                        public let closeCode: Int

                        /// The close reason, if any.
                        public let reason: String?

                        /// The error behind the close, such as the decoding error of a `1007` close or the transport error
                        /// of a `1006` close.
                        public let underlyingError: (any Error)?

                        public init(closeCode: Int, reason: String? = nil, underlyingError: (any Error)? = nil) {
                            self.closeCode = closeCode
                            self.reason = reason
                            self.underlyingError = underlyingError
                        }
                    }
                    """,
                )
            }

            SwiftGeneratedSyntax.parse("message channel") {
                try ClassDeclSyntax(
                    """
                    // ☠️☠️☠️ This is generated code, modify at your own risk
                    /// A message channel, open once the server accepted the WebSocket handshake.
                    ///
                    /// Send client messages with ``send(_:)`` and iterate the channel for server messages, from one task at a time.
                    /// Iteration skips message types the operation does not declare. It ends normally when either side closes the
                    /// channel with `1000`, and throws ``MessageChannelError`` otherwise. The channel closes with `1007` when a declared
                    /// message does not decode, `1003` on a binary message, and `1008` when more server messages wait than the incoming
                    /// buffer holds. Cancelling the iterating task closes the channel with `1001`. The channel never reconnects.
                    public final class MessageChannel<
                        ClientMessage: MessageChannelClientMessage,
                        ServerMessage: MessageChannelServerMessage
                    >: AsyncSequence, Sendable {
                        public typealias Element = ServerMessage
                        public typealias Failure = any Error

                        private let client: any RestClientProtocol
                        private let serverMessages: AsyncThrowingStream<ServerMessage, any Error>
                        private let state: MessageChannelState

                        /// - parameter connection: The open WebSocket connection
                        /// - parameter client: The client whose encoder and decoder code the messages. The channel keeps it, and
                        ///   its network session, open.
                        /// - parameter incomingBufferSize: How many server messages wait until they are iterated
                        public init(connection: WebSocketConnection, client: any RestClientProtocol, incomingBufferSize: Int) {
                            let (serverMessages, continuation) = AsyncThrowingStream.makeStream(
                                of: ServerMessage.self,
                                bufferingPolicy: .bufferingOldest(incomingBufferSize)
                            )
                            let state = MessageChannelState(connection: connection, finish: { continuation.finish(throwing: $0) })
                            self.client = client
                            self.serverMessages = serverMessages
                            self.state = state
                            let reader = Task {
                                do {
                                    for try await message in connection {
                                        guard case let .text(frame) = message else {
                                            state.fail(.unsupportedData, reason: "Binary messages are not supported")
                                            return
                                        }
                                        let serverMessage: ServerMessage?
                                        do {
                                            serverMessage = try ServerMessage(frame: frame, decoder: client.decoder)
                                        } catch {
                                            state.fail(.invalidFramePayloadData, reason: "Undecodable message", underlyingError: error)
                                            return
                                        }
                                        if let serverMessage, case .dropped = continuation.yield(serverMessage) {
                                            state.fail(.policyViolation, reason: "Too many buffered messages")
                                            return
                                        }
                                    }
                                    state.closedByServer()
                                } catch let error as POSIXError where error.code == .EMSGSIZE {
                                    state.end(MessageChannelError(closeCode: 1009, reason: "Message too long", underlyingError: error))
                                } catch is CancellationError {
                                    state.end(nil)
                                } catch {
                                    state.end(MessageChannelError(closeCode: 1006, reason: error.localizedDescription, underlyingError: error))
                                }
                            }
                            continuation.onTermination = { termination in
                                if case .cancelled = termination {
                                    state.close(code: .goingAway)
                                    reader.cancel()
                                }
                            }
                        }

                        /// Sends a message. Concurrent sends go out in the order they were made.
                        ///
                        /// - throws: ``MessageChannelError`` when the channel closed, the encoding error, or the transport error.
                        public func send(_ message: ClientMessage) async throws {
                            try await state.send(message.frame(encoder: client.encoder))
                        }

                        /// Closes the channel with `1000`. Iteration then ends normally, after the messages already received.
                        public func close() {
                            state.close(code: .normalClosure)
                        }

                        public func makeAsyncIterator() -> AsyncThrowingStream<ServerMessage, any Error>.Iterator {
                            serverMessages.makeAsyncIterator()
                        }
                    }
                    """,
                )
            }

            SwiftGeneratedSyntax.parse("message channel state") {
                try ClassDeclSyntax(
                    """
                    // ☠️☠️☠️ This is generated code, modify at your own risk
                    /// How a message channel ended, and the queue that keeps its sends in order.
                    final class MessageChannelState: Sendable {
                        private struct Value {
                            /// Set once the channel closed: `nil` when it ended normally.
                            var ending: MessageChannelError??
                            var lastSend: Task<Void, any Error>?
                        }

                        private let connection: WebSocketConnection
                        private let finish: @Sendable (MessageChannelError?) -> Void
                        private let value = Mutex(Value())

                        init(connection: WebSocketConnection, finish: @escaping @Sendable (MessageChannelError?) -> Void) {
                            self.connection = connection
                            self.finish = finish
                        }

                        func send(_ frame: String) async throws {
                            let send = try value.withLock { value throws(MessageChannelError) -> Task<Void, any Error> in
                                if let ending = value.ending {
                                    throw ending ?? MessageChannelError(closeCode: 1000)
                                }
                                let previous = value.lastSend
                                let send = Task { [connection] in
                                    _ = await previous?.result
                                    try await connection.send(.text(frame))
                                }
                                value.lastSend = send
                                return send
                            }
                            try await send.value
                        }

                        /// Closes the connection with `code`, and ends iteration normally.
                        func close(code: URLSessionWebSocketTask.CloseCode) {
                            end(nil)
                            connection.close(code: code)
                        }

                        /// Closes the connection with `code` because of a server message, and ends iteration with the error.
                        func fail(_ code: URLSessionWebSocketTask.CloseCode, reason: String, underlyingError: (any Error)? = nil) {
                            end(MessageChannelError(closeCode: code.rawValue, reason: reason, underlyingError: underlyingError))
                            connection.close(code: code, reason: Data(reason.utf8))
                        }

                        /// Ends iteration after the server's close frame: normally on `1000`, with the error otherwise.
                        func closedByServer() {
                            guard let code = connection.closeCode, code != .normalClosure else {
                                end(nil)
                                return
                            }
                            let reason = connection.closeReason.flatMap { String(bytes: $0, encoding: .utf8) }
                            end(MessageChannelError(closeCode: code.rawValue, reason: reason))
                        }

                        /// Ends iteration, unless the channel already ended.
                        func end(_ error: MessageChannelError?) {
                            let isFirst = value.withLock { value in
                                guard value.ending == nil else {
                                    return false
                                }
                                value.ending = .some(error)
                                return true
                            }
                            if isFirst {
                                finish(error)
                            }
                        }
                    }
                    """,
                )
            }

            SwiftGeneratedSyntax.parse("message channel frame") {
                try EnumDeclSyntax(
                    """
                    // ☠️☠️☠️ This is generated code, modify at your own risk
                    /// Encodes and decodes the JSON text frames of message channels, `{"type": "<wire name>", "data": <data>}`.
                    enum MessageChannelFrame {
                        /// Encodes a message without data.
                        static func encode(type: String, encoder: JSONEncoder) throws -> String {
                            try json(Envelope<Bool>(type: type, data: nil), encoder: encoder)
                        }

                        /// Encodes a message and its data.
                        static func encode(type: String, data: some Encodable, encoder: JSONEncoder) throws -> String {
                            try json(Envelope(type: type, data: data), encoder: encoder)
                        }

                        /// The wire name of a frame. Throws when the frame is not a JSON object with a string `type`.
                        static func type(of frame: String, decoder: JSONDecoder) throws -> String {
                            try decoder.decode(TypeField.self, from: Data(frame.utf8)).type
                        }

                        /// Decodes the data of a frame. Throws when the frame has no `data` or it does not decode.
                        static func data<Value: Decodable>(of frame: String, decoder: JSONDecoder) throws -> Value {
                            try decoder.decode(DataField<Value>.self, from: Data(frame.utf8)).data
                        }

                        private static func json(_ value: some Encodable, encoder: JSONEncoder) throws -> String {
                            guard let frame = try String(bytes: encoder.encode(JSONWireValue(value, encoder: encoder)), encoding: .utf8) else {
                                throw ApiError.requestEncodingFailed
                            }
                            return frame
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
                    """,
                )
            }
        }

        return SwiftSyntaxNode(source)
    }
}
