import Foundation
import GeneratorModels
import KotlinSpringBootGenerator
import Testing

struct KotlinSpringBootMessageChannelTests {
    private let draft = ApiTypeSchema.object(typeName: "Draft", properties: [.string("request_id", propertyName: "requestId")])
    private let note = ApiTypeSchema.object(typeName: "Note", properties: [.string("text")])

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
                ApiChannelMessage("note_added", note.asRef, propertyName: "noteAdded"),
                ApiChannelMessage("room_closing", propertyName: "roomClosing")
            ],
        )
    }

    private func package(chat: ApiOperation) -> ApiPackage {
        let status = ApiOperation.get(name: "status", path: .relative("/status"), security: .unsecured)
        return ApiPackage(name: "Channels", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Live", definitions: [ApiService(name: "Rooms", operations: [status, chat])])
        ])
    }

    private func files(in package: ApiPackage) throws -> [KotlinSpringBootGeneratedTextFile] {
        try KotlinSpringBootApiPackageGenerator(package: package).generatedFiles()
    }

    private func file(_ suffix: String, in package: ApiPackage) throws -> String {
        try #require(files(in: package).first { $0.relativePath.hasSuffix(suffix) }).contents
    }

    @Test func `client messages generate a serializable sealed type that decodes declared wire names`() throws {
        let message = try file("/live/rooms/LiveRoomsChatClientMessage.kt", in: package(chat: chat()))
        #expect(message.contains("import com.example.api.live.rooms.models.Draft"))
        #expect(message.contains("""
        @Serializable
        sealed interface LiveRoomsChatClientMessage {
            @Serializable
            @SerialName("say")
            data class Say(
                val data: Draft,
            ) : LiveRoomsChatClientMessage

            @Serializable
            @SerialName("typing")
            data object Typing : LiveRoomsChatClientMessage

            companion object : GeneratedClientMessageDecoder<LiveRoomsChatClientMessage> {
                override fun fromWireMessage(
                    message: GeneratedWireMessage,
                    json: Json,
                ): LiveRoomsChatClientMessage? =
                    when (message.type) {
                        "say" -> Say(json.decodeFromJsonElement(serializer<Draft>(), message.requireData()))
                        "typing" -> Typing
                        else -> null
                    }
            }
        }
        """))
    }

    @Test func `server messages generate a serializable sealed type that encodes wire names`() throws {
        let message = try file("/live/rooms/LiveRoomsChatServerMessage.kt", in: package(chat: chat()))
        #expect(message.contains("import com.example.api.live.rooms.models.Note"))
        #expect(message.contains("""
        @Serializable
        sealed interface LiveRoomsChatServerMessage : GeneratedServerMessage {
            @Serializable
            @SerialName("note_added")
            data class NoteAdded(
                val data: Note,
            ) : LiveRoomsChatServerMessage

            @Serializable
            @SerialName("room_closing")
            data object RoomClosing : LiveRoomsChatServerMessage

            override fun toWireMessage(json: Json): GeneratedWireMessage =
                when (this) {
                    is NoteAdded -> GeneratedWireMessage("note_added", json.encodeToJsonElement(serializer<Note>(), data))
                    is RoomClosing -> GeneratedWireMessage("room_closing")
                }
        }
        """))
        _ = try file("/live/rooms/models/Note.kt", in: package(chat: chat()))
    }

    @Test func `binary message data is coded as base64 like binary model properties`() throws {
        let package = package(chat: chat(
            clientMessages: [ApiChannelMessage("chunk", .binary)],
            serverMessages: [ApiChannelMessage("chunk", .binary)],
        ))
        let client = try file("/live/rooms/LiveRoomsChatClientMessage.kt", in: package)
        #expect(client.contains("import com.example.api.ByteArrayBase64Serializer"))
        #expect(client.contains("""
            data class Chunk(
                val data: Base64ByteArray,
            ) : LiveRoomsChatClientMessage {
        """))
        #expect(client.contains(
            #""chunk" -> Chunk(json.decodeFromJsonElement(ByteArrayBase64Serializer, message.requireData()))"#,
        ))
        let server = try file("/live/rooms/LiveRoomsChatServerMessage.kt", in: package)
        #expect(server.contains(
            #"is Chunk -> GeneratedWireMessage("chunk", json.encodeToJsonElement(ByteArrayBase64Serializer, data))"#,
        ))
    }

    @Test func `message channel service takes incoming client messages and returns a flow of server messages`() throws {
        let package = package(chat: chat())
        let service = try file("/live/rooms/LiveRoomsService.kt", in: package)
        #expect(service.contains("import kotlinx.coroutines.flow.Flow"))
        #expect(service.contains("""
            suspend fun chat(
                request: LiveRoomsChatRequest,
                incoming: Flow<LiveRoomsChatClientMessage>,
            ): Flow<LiveRoomsChatServerMessage>
        """))
        #expect(service.contains("""
            override suspend fun chat(
                request: LiveRoomsChatRequest,
                incoming: Flow<LiveRoomsChatClientMessage>,
            ): Flow<LiveRoomsChatServerMessage> = throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)
        """))
        let request = try file("/live/rooms/LiveRoomsChatRequest.kt", in: package)
        #expect(request.contains("val roomId: String,"))
    }

    @Test func `controller registers the channel and runs security, parameters and the service before the upgrade`() throws {
        let level = ApiTypeSchema.stringEnum(typeName: "Level", values: [(name: "Low", rawName: "low")])
        let package = package(chat: chat(security: .secured, parameters: [
            .query("nickname", .string()).optional,
            .query("limit", .int(10)),
            .query("tags", .stringArray()).optional,
            .query("level", .stringEnumValue(type: level)),
            .header("X-Client-Version", .string(), propertyName: "clientVersion").optional
        ]))
        let controller = try file("/live/rooms/LiveRoomsController.kt", in: package)
        #expect(controller.contains("""
        @RestController
        class LiveRoomsController(
            private val service: LiveRoomsService,
            private val security: GeneratedSecurityMiddleware,
            private val messageChannels: GeneratedMessageChannels,
        ) : WebSocketConfigurer {
            override fun registerWebSocketHandlers(registry: WebSocketHandlerRegistry) {
                messageChannels.register(registry, "/rooms/{room_id}/chat", LiveRoomsChatClientMessage, ::chat)
            }
        """))
        #expect(controller.contains("""
            private suspend fun chat(
                servletRequest: GeneratedHandshakeRequest,
                incoming: Flow<LiveRoomsChatClientMessage>,
            ): Flow<LiveRoomsChatServerMessage> {
                security.authorize(servletRequest, "Live.Rooms.Chat")
                val serviceRequest =
                    LiveRoomsChatRequest(
                        roomId = servletRequest.pathVariable("room_id"),
                        nickname = servletRequest.parameterValues("nickname")?.joinToString(","),
                        limit = servletRequest.parameterValues("limit")?.joinToString(",")?.ifEmpty { null }?.let { GeneratedHandshakeRequest.parse("limit") { it.toLong() } } ?: 10L,
                        tags = servletRequest.parameterValues("tags")?.parameterItems(),
                        level =
                            GeneratedHandshakeRequest.required(
                                "level",
                                servletRequest.parameterValues("level")?.joinToString(",")?.ifEmpty { null }?.let { GeneratedHandshakeRequest.parse("level") { Level.fromValue(it) } },
                            ),
                        clientVersion = servletRequest.headerValues("X-Client-Version")?.joinToString(","),
                        apiKey =
                            GeneratedHandshakeRequest.required(
                                "Authorization",
                                servletRequest.headerValues("Authorization")?.joinToString(","),
                            ),
                    )
                return service.chat(serviceRequest, incoming)
            }
        """))
        #expect(!controller.contains("@GetMapping(\"/rooms/{room_id}/chat\""))
        #expect(!controller.contains("badRequestOnParse"))
        #expect(controller.contains("@GetMapping(\"/status\")"))
    }

    @Test func `message channel runtime and websocket dependency are generated only for packages with channels`() throws {
        let withChannel = try files(in: package(chat: chat()))
        let runtime = try #require(withChannel.first { $0.relativePath.hasSuffix("/ApiMessageChannels.kt") }).contents
        #expect(runtime.contains("class GeneratedMessageChannels("))
        #expect(runtime.contains("@Value(\"\\${generated.message-channels.ping-interval:15s}\")"))
        #expect(runtime.contains("@Value(\"\\${generated.message-channels.max-message-size:1MB}\")"))
        #expect(runtime.contains("@Value(\"\\${generated.message-channels.incoming-buffer-size:64}\")"))
        #expect(runtime.contains("""
                    if (!request.headers.upgrade.equals("websocket", ignoreCase = true)) {
                        response.setStatusCode(HttpStatus.UPGRADE_REQUIRED)
                        response.headers.upgrade = "websocket"
                        return false
                    }
        """))
        let build = try #require(withChannel.first { $0.relativePath == "build.gradle.kts" }).contents
        #expect(build.contains("implementation(libs.spring.boot.starter.websocket)"))
        let versions = try #require(withChannel.first { $0.relativePath == "gradle/libs.versions.toml" }).contents
        #expect(versions.contains(
            #"spring-boot-starter-websocket = { module = "org.springframework.boot:spring-boot-starter-websocket" }"#,
        ))

        let status = ApiOperation.get(name: "status", path: .relative("/status"), security: .unsecured)
        let withoutChannel = try files(in: ApiPackage(name: "Plain", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Live", definitions: [ApiService(name: "Rooms", operations: [status])])
        ]))
        #expect(!withoutChannel.contains { $0.relativePath.hasSuffix("/ApiMessageChannels.kt") })
        let plainBuild = try #require(withoutChannel.first { $0.relativePath == "build.gradle.kts" }).contents
        #expect(!plainBuild.contains("websocket"))
        #expect(try !file("/live/rooms/LiveRoomsController.kt", in: ApiPackage(
            name: "Plain", targetDirUrl: URL(fileURLWithPath: "/unused"),
            modules: [ApiModule(name: "Live", definitions: [ApiService(name: "Rooms", operations: [status])])],
        )).contains("WebSocketConfigurer"))
    }

    @Test func `message class named after a type its file refers to is rejected before generation`() {
        #expect(throws: KotlinSpringBootGeneratorError.invalidOperation(
            operationName: "Chat",
            reason: #"has message names that shadow generated or referenced types: ["Note"]"#,
        )) {
            try files(in: package(chat: chat(serverMessages: [ApiChannelMessage("note", note.asRef)])))
        }
        #expect(throws: KotlinSpringBootGeneratorError.invalidOperation(
            operationName: "Chat",
            reason: #"has message names that shadow generated or referenced types: ["GeneratedWireMessage"]"#,
        )) {
            try files(in: package(chat: chat(clientMessages: [
                ApiChannelMessage("wire", propertyName: "generatedWireMessage")
            ])))
        }
    }

    @Test func `validates message channels before generation`() {
        let package = package(chat: chat(serverMessages: []))
        #expect(throws: ApiMessageChannelError.invalid(operationName: "Chat", violation: .noMessages(.server))) {
            try KotlinSpringBootApiPackageGenerator(package: package).generatedFiles()
        }
    }
}
