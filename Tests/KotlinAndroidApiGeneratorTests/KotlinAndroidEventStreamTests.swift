import Foundation
import GeneratorModels
import KotlinAndroidApiGenerator
import Testing

struct KotlinAndroidEventStreamTests {
    private let note = ApiTypeSchema.object(typeName: "Note", properties: [.string("text")])

    private func watch(resumable: Bool = false, events: [ApiStreamEvent]) -> ApiOperation {
        ApiOperation.get(
            name: "watch",
            path: .relative("/watch"),
            security: .unsecured,
            parameters: [.query("channel", .string()).optional],
            events: .eventStream(resumable: resumable, events: events),
        )
    }

    private func package(watch: ApiOperation) -> ApiPackage {
        let status = ApiOperation.get(name: "status", path: .relative("/status"), security: .unsecured)
        return ApiPackage(name: "Streams", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Live", definitions: [ApiService(name: "Feed", operations: [status, watch], references: [note])])
        ])
    }

    private func generatedFile(
        _ suffix: String,
        watch: ApiOperation,
        options: KotlinAndroidGeneratorOptions = .init(),
    ) throws -> String {
        let files = try KotlinAndroidApiPackageGenerator(package: package(watch: watch), options: options).generatedFiles()
        return try #require(files.first { $0.relativePath.hasSuffix(suffix) }).contents
    }

    @Test func `operation declares a sealed event type with data classes and data objects`() throws {
        let operation = try generatedFile("/live/feed/WatchOperation.kt", watch: watch(events: [
            ApiStreamEvent("note_added", note.asRef, propertyName: "noteAdded"),
            ApiStreamEvent("heartbeat")
        ]))
        #expect(operation.contains("""
            sealed interface Event {
                data class NoteAdded(
                    val data: Note,
                ) : Event

                data object Heartbeat : Event
        """))
        #expect(operation.contains("internal val streamEvents: List<ApiStreamEventType<Event>> ="))
        #expect(operation.contains("ApiStreamEventType.Data(\"note_added\", serializer<Note>()) { NoteAdded(it) },"))
        #expect(operation.contains("ApiStreamEventType.Empty(\"heartbeat\", Heartbeat),"))
        #expect(operation.contains("import com.example.api.live.feed.models.Note"))
        #expect(operation.contains("accept = \"text/event-stream\","))
    }

    @Test func `binary event data decodes from base64 like binary model properties`() throws {
        let operation = try generatedFile("/live/feed/WatchOperation.kt", watch: watch(events: [ApiStreamEvent("chunk", .binary)]))
        #expect(operation.contains("import com.example.api.ByteArrayBase64Serializer"))
        #expect(operation.contains("ApiStreamEventType.Data(\"chunk\", ByteArrayBase64Serializer) { Chunk(it) },"))
    }

    @Test func `service returns a cold flow of events that connects on collect`() throws {
        let service = try generatedFile("/live/feed/LiveFeedApi.kt", watch: watch(events: [ApiStreamEvent("heartbeat")]))
        #expect(service.contains("""
            fun watch(
                channel: String? = null,
            ): Flow<WatchOperation.Event>
        """))
        #expect(service.contains("""
            override fun watch(
                channel: String?,
            ): Flow<WatchOperation.Event> =
                flow {
                    val request = WatchOperation.Request(channel = channel)
                    val messages =
                        client.stream(
                            request = request,
                            events = WatchOperation.Event.streamEvents,
                            validStatusCodes = setOf(200),
                        )
                    emitAll(messages.map { it.event })
                }
        """))
        #expect(!service.contains("import com.example.api.ApiStreamEventType"))
        for flowImport in ["Flow", "emitAll", "flow", "map"] {
            #expect(service.contains("import kotlinx.coroutines.flow.\(flowImport)\n"))
        }
    }

    @Test func `resumable operation sends last event id and yields stream messages`() throws {
        let watch = watch(resumable: true, events: [ApiStreamEvent("note_added", note.asRef)])
        let service = try generatedFile("/live/feed/LiveFeedApi.kt", watch: watch)
        #expect(service.contains("""
            fun watch(
                channel: String? = null,
                lastEventId: String? = null,
            ): Flow<StreamMessage<WatchOperation.Event>>
        """))
        #expect(service.contains("val request = WatchOperation.Request(channel = channel, lastEventId = lastEventId)"))
        #expect(service.contains("emitAll(messages)"))
        #expect(service.contains("import com.example.api.StreamMessage"))
        let operation = try generatedFile("/live/feed/WatchOperation.kt", watch: watch)
        #expect(operation.contains("val lastEventId: String? = null,"))
        #expect(operation.contains("lastEventId?.takeIf { it.isNotEmpty() }?.let { values[\"Last-Event-ID\"] = it }"))
    }

    @Test func `mocks record stream calls and fail without a handler`() throws {
        let mocks = try generatedFile(
            "/testing/ApiModulesMocks.kt",
            watch: watch(resumable: true, events: [ApiStreamEvent("heartbeat")]),
            options: .init(generateMocks: true),
        )
        let request = "com.example.api.live.feed.WatchOperation.Request"
        let event = "com.example.api.live.feed.WatchOperation.Event"
        #expect(mocks.contains("val watchCalls = mutableListOf<\(request)>()"))
        #expect(mocks.contains("var watchHandler: (\(request)) -> Flow<StreamMessage<\(event)>> = {\n        error(\"No mock handler for watch\")"))
        #expect(mocks.contains("return watchHandler(request)"))
        #expect(mocks.contains("override fun watch("))
        #expect(mocks.contains("import kotlinx.coroutines.flow.Flow\n"))
        #expect(mocks.contains("import com.example.api.StreamMessage\n"))
    }

    @Test(arguments: [
        (ApiStreamEvent("Note", ApiTypeSchema.object(typeName: "Note", properties: [.string("text")]).asRef), "Note"),
        (ApiStreamEvent("note", .array(ApiTypeSchema.object(typeName: "Note", properties: [.string("text")]).asRef)), "Note"),
        (ApiStreamEvent("string", .string()), "String"),
        (ApiStreamEvent("list", .array(.int())), "List"),
        (ApiStreamEvent("list"), "List"),
        (ApiStreamEvent("boolean", .bool()), "Boolean"),
        (ApiStreamEvent("long", .int64()), "Long"),
        (ApiStreamEvent("event"), "Event"),
        (ApiStreamEvent("companion"), "Companion")
    ])
    func `event class names must not shadow generated or referenced types`(event: ApiStreamEvent, shadowedName: String) {
        #expect(throws: KotlinAndroidGeneratorError.invalidOperation(
            operationName: "Watch",
            reason: "has event names that shadow generated or referenced types: [\"\(shadowedName)\"]",
        )) {
            try KotlinAndroidApiPackageGenerator(package: package(watch: watch(events: [event]))).generatedFiles()
        }
    }

    @Test func `resumable operation rejects a parameter named lastEventId`() {
        let watch = ApiOperation.get(
            name: "watch",
            path: .relative("/watch"),
            security: .unsecured,
            parameters: [.query("lastEventId", .string())],
            events: .eventStream(resumable: true) { ApiStreamEvent("heartbeat") },
        )
        #expect(throws: KotlinAndroidGeneratorError.self) {
            try KotlinAndroidApiPackageGenerator(package: package(watch: watch)).generatedFiles()
        }
    }

    @Test func `android client validates event streams before generation`() {
        let package = package(watch: watch(events: []))
        #expect(throws: ApiEventStreamError.invalid(operationName: "Watch", violation: .noEvents)) {
            try KotlinAndroidApiPackageGenerator(package: package).generatedFiles()
        }
    }

    @Test func `android client ignores backend only event streams`() {
        let package = package(watch: watch(events: [ApiStreamEvent("heartbeat")]).backendOnly())
        #expect(throws: Never.self) {
            try KotlinAndroidApiPackageGenerator(package: package).generatedFiles()
        }
    }

    @Test func `rest client stream has a default that fails clearly for clients without stream`() throws {
        let runtime = try generatedFile("/ApiRuntime.kt", watch: watch(events: [ApiStreamEvent("heartbeat")]))
        #expect(runtime.contains("): Flow<StreamMessage<E>> ="))
        #expect(runtime.contains("flow {"))
        #expect(runtime.contains("throw UnsupportedOperationException(\"event streams need a RestClient that implements stream\")"))
    }

    @Test func `event stream idle timeout is a runtime option that defaults to sixty seconds`() throws {
        let runtime = try generatedFile("/ApiRuntime.kt", watch: watch(events: [ApiStreamEvent("heartbeat")]))
        #expect(runtime.contains("import kotlin.time.Duration\n"))
        #expect(runtime.contains("import kotlin.time.Duration.Companion.seconds\n"))
        #expect(runtime.occurrences(of: "eventStreamIdleTimeout: Duration = 60.seconds,") == 2)
        #expect(runtime.contains("eventStreamIdleTimeout = eventStreamIdleTimeout,"))
    }

    @Test func `event stream read timeout is an idle timeout with the call timeout disabled`() throws {
        let runtime = try generatedFile("/ApiRuntime.kt", watch: watch(events: [ApiStreamEvent("heartbeat")]))
        #expect(runtime.contains("""
                    .readTimeout(
                        if (eventStreamIdleTimeout.isInfinite()) 0 else eventStreamIdleTimeout.inWholeMilliseconds,
                        TimeUnit.MILLISECONDS,
                    )
        """))
        #expect(runtime.contains(".callTimeout(0, TimeUnit.MILLISECONDS)"))
        #expect(!runtime.contains("readTimeout(0, TimeUnit.MILLISECONDS)"))
    }

    @Test func `event stream idle timeout accepts infinity and rejects values okhttp cannot take`() throws {
        let runtime = try generatedFile("/ApiRuntime.kt", watch: watch(events: [ApiStreamEvent("heartbeat")]))
        #expect(runtime.contains("""
                require(eventStreamIdleTimeout.isInfinite() || eventStreamIdleTimeout.inWholeMilliseconds in 1L..Int.MAX_VALUE) {
                    "eventStreamIdleTimeout must be Duration.INFINITE or between 1 and ${Int.MAX_VALUE} milliseconds"
                }
        """))
    }

    @Test func `koin module forwards the event stream idle timeout to the rest client`() throws {
        let koin = try generatedFile(
            "/ApiKoinModule.kt",
            watch: watch(events: [ApiStreamEvent("heartbeat")]),
            options: .init(generateKoinModule: true),
        )
        #expect(koin.contains("eventStreamIdleTimeout: Duration = 60.seconds,"))
        #expect(koin.contains("eventStreamIdleTimeout = eventStreamIdleTimeout,"))
        #expect(koin.contains("import kotlin.time.Duration\n"))
        #expect(koin.contains("import kotlin.time.Duration.Companion.seconds\n"))
    }
}

private extension String {
    func occurrences(of needle: String) -> Int {
        components(separatedBy: needle).count - 1
    }
}
