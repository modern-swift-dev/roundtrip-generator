import Foundation
import GeneratorModels
import SwiftApiGenerator
import Testing

struct SwiftApiMessageChannelTests {
    private let draft = ApiTypeSchema.object(typeName: "Draft", properties: [.string("text")])

    private func chat(security: ApiAuthorizationHeaderPolicy = .unsecured, serverMessages: [ApiChannelMessage]) -> ApiOperation {
        ApiOperation.webSocket(
            name: "chat",
            path: .relative("/chat"),
            security: security,
            parameters: [.header("X-Client-Version", .string(), propertyName: "clientVersion").optional],
            clientMessages: [ApiChannelMessage("say", draft.asRef), ApiChannelMessage("typing")],
            serverMessages: serverMessages,
        )
    }

    private func package(chat: ApiOperation) -> ApiPackage {
        let status = ApiOperation.get(name: "status", path: .relative("/status"), security: .unsecured)
        return ApiPackage(name: "Channels", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Live", definitions: [ApiService(name: "Rooms", operations: [status, chat], references: [draft])])
        ])
    }

    private func generatedFile(_ suffix: String, chat: ApiOperation) throws -> String {
        let files = try ApiPackageGenerator(package: package(chat: chat)).generatedFiles()
        return try #require(files.first { $0.relativePath.hasSuffix(suffix) }).contents.whitespaceCollapsed
    }

    @Test func `swift client generates a client message enum encoded with wire names`() throws {
        let code = try generatedFile("LiveRooms+ChatOperation.generated.swift", chat: chat(serverMessages: [ApiChannelMessage("message")]))
        #expect(code.contains("public enum ClientMessage: MessageChannelClientMessage {"))
        #expect(code.contains("case say(Draft)"))
        #expect(code.contains("case typing /// Encodes"))
        #expect(code.contains("public func frame(encoder: JSONEncoder) throws -> String {"))
        #expect(code.contains("""
                    case let .say(data):
                        try MessageChannelFrame.encode(type: "say", data: data, encoder: encoder)
                    case .typing:
                        try MessageChannelFrame.encode(type: "typing", encoder: encoder)
        """.whitespaceCollapsed))
    }

    @Test func `swift client generates a server message enum decoded from wire names`() throws {
        let code = try generatedFile("LiveRooms+ChatOperation.generated.swift", chat: chat(serverMessages: [
            ApiChannelMessage("message", draft.asRef),
            ApiChannelMessage("room_closing", propertyName: "roomClosing")
        ]))
        #expect(code.contains("public enum ServerMessage: MessageChannelServerMessage {"))
        #expect(code.contains("case message(Draft)"))
        #expect(code.contains("case roomClosing /// Decodes"))
        #expect(code.contains("public init?(frame: String, decoder: JSONDecoder) throws {"))
        #expect(code.contains("""
                switch try MessageChannelFrame.type(of: frame, decoder: decoder) {
                    case "message":
                        self = try .message(MessageChannelFrame.data(of: frame, decoder: decoder))
                    case "room_closing":
                        self = .roomClosing
                    default:
                        return nil
        """.whitespaceCollapsed))
    }

    @Test func `swift client opens channels through the rest client with the authorization header`() throws {
        let code = try generatedFile("LiveRoomsApi.generated.swift", chat: chat(security: .secured, serverMessages: [ApiChannelMessage("message")]))
        #expect(code.contains("""
        func chat( request: LiveRoomsApi.ChatOperation.Request ) async throws -> MessageChannel<LiveRoomsApi.ChatOperation.ClientMessage, LiveRoomsApi.ChatOperation.ServerMessage>
        """.whitespaceCollapsed))
        #expect(code.contains("""
        public init(client: any RestClientProtocol, incomingMessageBufferSize: Int = 64) {
            precondition(incomingMessageBufferSize > 0, "The incoming message buffer size must be positive")
            self.client = client
            self.incomingMessageBufferSize = incomingMessageBufferSize
        }
        """.whitespaceCollapsed))
        #expect(code.contains("""
        public func chat(request: ChatOperation.Request) async throws -> MessageChannel<ChatOperation.ClientMessage, ChatOperation.ServerMessage> {
            var adaptedRequest = request
            if adaptedRequest.apiKey.isEmpty {
                adaptedRequest.apiKey = try await client.requireApiKey()
            }
            let connection = try await client.webSocket(request: adaptedRequest)
            return MessageChannel(connection: connection, client: client, incomingBufferSize: incomingMessageBufferSize)
        }
        """.whitespaceCollapsed))
    }

    @Test func `swift client sends header parameters as real headers on the handshake`() throws {
        let code = try generatedFile("LiveRooms+ChatOperation.generated.swift", chat: chat(serverMessages: [ApiChannelMessage("message")]))
        #expect(code.contains("values[\"X-Client-Version\"] = "))
        #expect(code.contains("request.httpMethod = \"GET\""))
    }

    @Test func `swift client generates the message channel runtime only when an operation declares a channel`() throws {
        let withChannel = try ApiPackageGenerator(package: package(chat: chat(serverMessages: [ApiChannelMessage("message")]))).generatedFiles()
        let runtime = try #require(withChannel.first { $0.relativePath == "MessageChannels.generated.swift" }).contents.whitespaceCollapsed
        #expect(runtime.contains(
            "public final class MessageChannel< ClientMessage: MessageChannelClientMessage, ServerMessage: MessageChannelServerMessage >: AsyncSequence, Sendable",
        ))
        #expect(runtime.contains("public struct MessageChannelError: Error, Sendable"))
        #expect(runtime.contains("encoder.encode(JSONWireValue(value, encoder: encoder))"))
        #expect(withChannel.contains { $0.relativePath == "JSONWireValue.generated.swift" })

        let status = ApiOperation.get(name: "status", path: .relative("/status"), security: .unsecured)
        let withoutChannel = ApiPackage(name: "Plain", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Live", definitions: [ApiService(name: "Rooms", operations: [status])])
        ])
        let files = try ApiPackageGenerator(package: withoutChannel).generatedFiles()
        #expect(!files.contains { $0.relativePath == "MessageChannels.generated.swift" })
        #expect(!files.contains { $0.relativePath == "JSONWireValue.generated.swift" })
        let api = try #require(files.first { $0.relativePath.hasSuffix("LiveRoomsApi.generated.swift") }).contents
        #expect(!api.contains("incomingMessageBufferSize"))
    }

    @Test func `validates message channels before generation`() {
        let package = package(chat: chat(serverMessages: []))
        #expect(throws: ApiMessageChannelError.invalid(operationName: "Chat", violation: .noMessages(.server))) {
            try ApiPackageGenerator(package: package).generatedFiles()
        }
    }

    @Test func `ignores backend only message channels`() throws {
        let package = package(chat: chat(serverMessages: [ApiChannelMessage("message")]).backendOnly())
        let files = try ApiPackageGenerator(package: package).generatedFiles()
        #expect(!files.contains { $0.relativePath == "MessageChannels.generated.swift" })
    }
}

private extension String {
    /// The code with every run of whitespace replaced by one space, so expectations ignore formatting.
    var whitespaceCollapsed: String {
        split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }
}
