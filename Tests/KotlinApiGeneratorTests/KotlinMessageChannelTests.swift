import Foundation
import GeneratorBuilder
import GeneratorModels
@testable import KotlinApiGenerator
import Testing

struct KotlinMessageChannelTests {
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

    private func file(_ name: String, in files: [KotlinGeneratedTextFile]) throws -> String {
        try #require(files.first { $0.relativePath.hasSuffix("/\(name)") }?.contents)
    }

    @Test func `message channel nests serializable client and server message types coded against the wire names`() throws {
        let operation = try file("ChatOperation.kt", in: KotlinApiPackageGenerator(package: package(chat: chat())).generatedFiles())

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
        #expect(operation.contains("import kotlinx.serialization.SerialName"))
        #expect(operation.contains("import kotlinx.serialization.Serializable"))
        #expect(operation.contains("import com.example.api.live.rooms.models.Draft"))
    }

    @Test func `byte array message data is coded as base64`() throws {
        let channel = chat(clientMessages: [ApiChannelMessage("upload", .binary)])
        let operation = try file("ChatOperation.kt", in: KotlinApiPackageGenerator(package: package(chat: channel)).generatedFiles())

        #expect(operation.contains("""
                data class Upload(
                    @Serializable(with = ByteArrayBase64Serializer::class)
                    val data: ByteArray,
                ) : ClientMessage
        """))
        #expect(operation.contains("import com.example.api.ByteArrayBase64Serializer"))
    }

    @Test func `secured message channels resolve the api key and suspend until the handshake succeeds`() throws {
        let channel = chat(security: .secured, parameters: [.header("X-Client-Version", .string(), propertyName: "clientVersion").optional])
        let files = try KotlinApiPackageGenerator(package: package(chat: channel)).generatedFiles()
        let service = try file("LiveRoomsApi.kt", in: files)
        let operation = try file("ChatOperation.kt", in: files)

        #expect(service.contains("""
            @NativeCoroutines
            suspend fun chat(
                request: ChatOperation.Request,
            ): MessageChannel<ChatOperation.ClientMessage, ChatOperation.ServerMessage>
        """))
        #expect(service.contains("""
            override suspend fun chat(
                request: ChatOperation.Request,
            ): MessageChannel<ChatOperation.ClientMessage, ChatOperation.ServerMessage> {
                val adaptedRequest = request.copy(apiKey = request.apiKey?.takeIf { it.isNotBlank() } ?: client.requireApiKey())
                return client.messageChannel(
                    request = adaptedRequest,
                    validStatusCodes = setOf(101),
                    clientMessageSerializer = ChatOperation.ClientMessage.serializer(),
                    serverMessageSerializer = ChatOperation.ServerMessage.serializer(),
                )
            }
        """))
        #expect(service.contains("import com.example.api.MessageChannel"))
        #expect(operation.contains(#"apiKey?.takeIf { it.isNotBlank() }?.let { values["Authorization"] = it.toApiFormValue() }"#))
        #expect(operation.contains(#"clientVersion?.let { values["X-Client-Version"] = it.toApiFormValue() }"#))
        #expect(operation.contains(#"method = "GET","#))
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
        let package = package(chat: chat(clientMessages: [message]))
        #expect(throws: KotlinGeneratorError.invalidOperation(
            operationName: "Chat",
            reason: "has channel message names that shadow generated or referenced types: [\"\(shadowedName)\"]",
        )) {
            try KotlinApiPackageGenerator(package: package).generatedFiles()
        }
    }

    @Test func `runtime opens message channels over the ktor websockets plugin`() {
        let runtime = KotlinRuntimeEmitter().kotlinCode(packageName: "com.example.api").toString()

        #expect(runtime.contains("""
        interface MessageChannel<C : Any, S : Any> {
        """))
        #expect(runtime.contains("""
            @NativeCoroutinesIgnore
            suspend fun <C : Any, S : Any> messageChannel(
                request: ApiRequestConvertible,
                validStatusCodes: Set<Int>,
                clientMessageSerializer: KSerializer<C>,
                serverMessageSerializer: KSerializer<S>,
            ): MessageChannel<C, S> = throw UnsupportedOperationException("message channels need a RestClient that implements messageChannel")
        """))
        #expect(runtime.contains("private val maxChannelMessageSize: Int = 1_048_576,"))
        #expect(runtime.contains("private val channelMessageBufferSize: Int = 64,"))
        #expect(runtime.contains("httpClient.config { install(WebSockets) }"))
        #expect(runtime.contains("import io.ktor.client.plugins.websocket.WebSockets"))
    }

    @Test func `koin module passes the message channel limits to the client`() throws {
        let files = try KotlinApiPackageGenerator(package: package(chat: chat()), options: .init(generateKoinModule: true)).generatedFiles()
        let koin = try file("ApiKoinModule.kt", in: files)

        #expect(koin.contains("    maxChannelMessageSize: Int = 1_048_576,\n    channelMessageBufferSize: Int = 64,\n"))
        #expect(koin.contains("                maxChannelMessageSize = maxChannelMessageSize,\n                channelMessageBufferSize = channelMessageBufferSize,\n"))
    }

    @Test func `validates message channels before generation`() {
        let package = package(chat: chat(serverMessages: []))
        #expect(throws: ApiMessageChannelError.invalid(operationName: "Chat", violation: .noMessages(.server))) {
            try KotlinApiPackageGenerator(package: package).generatedFiles()
        }
    }

    @Test func `ignores backend only message channels`() throws {
        let files = try KotlinApiPackageGenerator(package: package(chat: chat().backendOnly())).generatedFiles()
        #expect(!files.contains { $0.relativePath.hasSuffix("/ChatOperation.kt") })
    }
}
