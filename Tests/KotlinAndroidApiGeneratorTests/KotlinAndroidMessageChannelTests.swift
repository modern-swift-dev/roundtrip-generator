import Foundation
import GeneratorModels
import KotlinAndroidApiGenerator
import Testing

struct KotlinAndroidMessageChannelTests {
    private let draft = ApiTypeSchema.object(typeName: "Draft", properties: [.string("text")])
    private let line = ApiTypeSchema.object(typeName: "Line", properties: [.string("text")])

    private func chat(
        security: ApiAuthorizationHeaderPolicy = .unsecured,
        parameters: [ApiParameter] = [],
        clientMessages: [ApiChannelMessage]? = nil,
        serverMessages: [ApiChannelMessage]? = nil,
    ) -> ApiOperation {
        ApiOperation.webSocket(
            name: "chat",
            path: .relative("/rooms/{room_id}/chat"),
            security: security,
            parameters: [.path("room_id", .string(), propertyName: "roomId")] + parameters,
            clientMessages: clientMessages ?? [ApiChannelMessage("say", draft.asRef), ApiChannelMessage("typing")],
            serverMessages: serverMessages ?? [
                ApiChannelMessage("posted", line.asRef),
                ApiChannelMessage("member_typing", .string(), propertyName: "memberTyping"),
                ApiChannelMessage("room_closing", propertyName: "roomClosing")
            ],
        )
    }

    private func package(chat: ApiOperation) -> ApiPackage {
        let status = ApiOperation.get(name: "status", path: .relative("/status"), security: .unsecured)
        return ApiPackage(name: "Channels", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Live", definitions: [ApiService(name: "Rooms", operations: [status, chat], references: [draft, line])])
        ])
    }

    private func generatedFile(
        _ suffix: String,
        chat: ApiOperation,
        options: KotlinAndroidGeneratorOptions = .init(),
    ) throws -> String {
        let files = try KotlinAndroidApiPackageGenerator(package: package(chat: chat), options: options).generatedFiles()
        return try #require(files.first { $0.relativePath.hasSuffix(suffix) }).contents
    }

    @Test func `message channel nests serializable client and server message types coded against the wire names`() throws {
        let operation = try generatedFile("/live/rooms/ChatOperation.kt", chat: chat())

        #expect(operation.contains("""
            @Serializable
            sealed interface ClientMessage {
                @Serializable
                @SerialName("say")
                data class Say(
                    val data: Draft,
                ) : ClientMessage

                @Serializable
                @SerialName("typing")
                data object Typing : ClientMessage
            }

            @Serializable
            sealed interface ServerMessage {
                @Serializable
                @SerialName("posted")
                data class Posted(
                    val data: Line,
                ) : ServerMessage

                @Serializable
                @SerialName("member_typing")
                data class MemberTyping(
                    val data: String,
                ) : ServerMessage

                @Serializable
                @SerialName("room_closing")
                data object RoomClosing : ServerMessage
            }
        """))
        #expect(operation.contains("import kotlinx.serialization.SerialName\n"))
        #expect(operation.contains("import kotlinx.serialization.Serializable\n"))
        #expect(operation.contains("import com.example.api.live.rooms.models.Draft\n"))
        #expect(operation.contains(#"method = "GET","#))
    }

    @Test func `byte array message data is coded as base64`() throws {
        let operation = try generatedFile("/live/rooms/ChatOperation.kt", chat: chat(clientMessages: [ApiChannelMessage("upload", .binary)]))

        #expect(operation.contains("""
                data class Upload(
                    @Serializable(with = ByteArrayBase64Serializer::class)
                    val data: ByteArray,
                ) : ClientMessage
        """))
        #expect(operation.contains("import com.example.api.ByteArrayBase64Serializer\n"))
    }

    @Test func `secured message channels resolve the api key and suspend until the handshake succeeds`() throws {
        let channel = chat(security: .secured, parameters: [.header("X-Client-Version", .string(), propertyName: "clientVersion").optional])
        let service = try generatedFile("/live/rooms/LiveRoomsApi.kt", chat: channel)
        let operation = try generatedFile("/live/rooms/ChatOperation.kt", chat: channel)

        #expect(service.contains("""
            suspend fun chat(
                roomId: String,
                clientVersion: String? = null,
                apiKey: String? = null,
            ): MessageChannel<ChatOperation.ClientMessage, ChatOperation.ServerMessage>
        """))
        #expect(service.contains("""
            override suspend fun chat(
                roomId: String,
                clientVersion: String?,
                apiKey: String?,
            ): MessageChannel<ChatOperation.ClientMessage, ChatOperation.ServerMessage> {
                val request = ChatOperation.Request(roomId = roomId, clientVersion = clientVersion, apiKey = apiKey)
                val adaptedRequest = request.copy(apiKey = request.apiKey?.takeIf { it.isNotBlank() } ?: client.requireApiKey())
                return client.messageChannel(
                    request = adaptedRequest,
                    validStatusCodes = setOf(101),
                    clientMessageSerializer = ChatOperation.ClientMessage.serializer(),
                    serverMessageSerializer = ChatOperation.ServerMessage.serializer(),
                )
            }
        """))
        #expect(service.contains("import com.example.api.MessageChannel\n"))
        #expect(operation.contains(#"values["Authorization"]"#))
        #expect(operation.contains(#"clientVersion?.let { values["X-Client-Version"] = it.toApiFormValue() }"#))
    }

    @Test(arguments: [
        (ApiChannelMessage("client_message"), "ClientMessage"),
        (ApiChannelMessage("server_message"), "ServerMessage"),
        (ApiChannelMessage("companion"), "Companion"),
        (ApiChannelMessage("serializable"), "Serializable"),
        (ApiChannelMessage("serial_name"), "SerialName"),
        (ApiChannelMessage("draft", ApiTypeSchema.object(typeName: "Draft", properties: [.string("text")]).asRef), "Draft")
    ])
    func `message class names must not shadow generated or referenced types`(message: ApiChannelMessage, shadowedName: String) {
        #expect(throws: KotlinAndroidGeneratorError.invalidOperation(
            operationName: "Chat",
            reason: "has channel message names that shadow generated or referenced types: [\"\(shadowedName)\"]",
        )) {
            try KotlinAndroidApiPackageGenerator(package: package(chat: chat(clientMessages: [message]))).generatedFiles()
        }
    }

    @Test func `runtime opens message channels over okhttp websockets`() throws {
        let runtime = try generatedFile("/ApiRuntime.kt", chat: chat())

        #expect(runtime.contains("interface MessageChannel<C : Any, S : Any> {"))
        #expect(runtime.contains("""
            suspend fun <C : Any, S : Any> messageChannel(
                request: ApiRequestConvertible,
                validStatusCodes: Set<Int>,
                clientMessageSerializer: KSerializer<C>,
                serverMessageSerializer: KSerializer<S>,
            ): MessageChannel<C, S> = throw UnsupportedOperationException("message channels need a RestClient that implements messageChannel")
        """))
        #expect(runtime.occurrences(of: "maxChannelMessageSize: Int = 1_048_576,") == 2)
        #expect(runtime.occurrences(of: "channelMessageBufferSize: Int = 64,") == 2)
        #expect(runtime.contains("httpClient.newWebSocket("))
        #expect(runtime.contains("import okhttp3.WebSocketListener\n"))
    }

    @Test func `koin module passes the message channel limits to the client`() throws {
        let koin = try generatedFile("/ApiKoinModule.kt", chat: chat(), options: .init(generateKoinModule: true))

        #expect(koin.contains("    maxChannelMessageSize: Int = 1_048_576,\n    channelMessageBufferSize: Int = 64,\n"))
        #expect(koin.contains("                maxChannelMessageSize = maxChannelMessageSize,\n                channelMessageBufferSize = channelMessageBufferSize,\n"))
    }

    @Test func `mocks hand out test message channels from the handler`() throws {
        let mocks = try generatedFile("/testing/ApiModulesMocks.kt", chat: chat(), options: .init(generateMocks: true))
        let operation = "com.example.api.live.rooms.ChatOperation"
        let channel = "TestMessageChannel<\(operation).ClientMessage, \(operation).ServerMessage>"

        #expect(mocks.contains("val chatCalls = mutableListOf<\(operation).Request>()"))
        #expect(mocks.contains("var chatHandler: suspend (\(operation).Request) -> \(channel) = {\n        error(\"No mock handler for chat\")"))
        #expect(mocks.contains("""
            override suspend fun chat(
                roomId: String,
            ): MessageChannel<\(operation).ClientMessage, \(operation).ServerMessage> {
        """))
        #expect(mocks.contains("return chatHandler(request)"))
        #expect(mocks.contains("class TestMessageChannel<C : Any, S : Any> : MessageChannel<C, S> {"))
        #expect(mocks.contains("fun emit(message: S)"))
        #expect(mocks.contains("fun close(\n        code: Int,\n        reason: String = \"\",\n    )"))
        #expect(mocks.contains("import com.example.api.MessageChannel\n"))
    }

    @Test func `mocks declare no test message channel without message channels`() throws {
        let files = try KotlinAndroidApiPackageGenerator(package: package(chat: chat().backendOnly()), options: .init(generateMocks: true))
            .generatedFiles()
        let mocks = try #require(files.first { $0.relativePath.hasSuffix("/testing/ApiModulesMocks.kt") }).contents

        #expect(!mocks.contains("TestMessageChannel"))
    }

    @Test func `validates message channels before generation`() {
        let package = package(chat: chat(serverMessages: []))
        #expect(throws: ApiMessageChannelError.invalid(operationName: "Chat", violation: .noMessages(.server))) {
            try KotlinAndroidApiPackageGenerator(package: package).generatedFiles()
        }
    }

    @Test func `ignores backend only message channels`() throws {
        let files = try KotlinAndroidApiPackageGenerator(package: package(chat: chat().backendOnly())).generatedFiles()
        #expect(!files.contains { $0.relativePath.hasSuffix("/ChatOperation.kt") })
    }
}

private extension String {
    func occurrences(of needle: String) -> Int {
        components(separatedBy: needle).count - 1
    }
}
