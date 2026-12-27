import Foundation
import GeneratorBuilder
import GeneratorModels
@testable import KotlinApiGenerator
import Testing

struct KotlinEventStreamTests {
    private func watch(events: [ApiStreamEvent]) -> ApiOperation {
        ApiOperation.get(name: "watch", path: .relative("/watch"), security: .unsecured, events: .eventStream(events: events))
    }

    private func package(watch: ApiOperation) -> ApiPackage {
        let status = ApiOperation.get(name: "status", path: .relative("/status"), security: .unsecured)
        return ApiPackage(name: "Streams", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Live", definitions: [ApiService(name: "Feed", operations: [status, watch])])
        ])
    }

    private func file(_ name: String, in files: [KotlinGeneratedTextFile]) throws -> String {
        try #require(files.first { $0.relativePath.hasSuffix("/\(name)") }?.contents)
    }

    @Test func `event stream nests a sealed event type with data classes and data objects in the operation`() throws {
        let notice = ApiTypeSchema.object(typeName: "Notice", properties: [.string("text")])
        let package = package(watch: watch(events: [
            ApiStreamEvent("posted", notice.asRef),
            ApiStreamEvent("row_ready", .array(notice.asRef), propertyName: "rowReady"),
            ApiStreamEvent("heartbeat")
        ]))
        let files = try KotlinApiPackageGenerator(package: package).generatedFiles()
        let operation = try file("WatchOperation.kt", in: files)

        #expect(files.contains { $0.relativePath.hasSuffix("/live/feed/models/Notice.kt") })
        #expect(operation.contains("""
            sealed interface Event {
                data class Posted(
                    val data: Notice,
                ) : Event

                data class RowReady(
                    val data: List<Notice>,
                ) : Event

                data object Heartbeat : Event
            }
        """))
    }

    @Test(arguments: [
        (ApiStreamEvent("Note", ApiTypeSchema.object(typeName: "Note", properties: [.string("text")]).asRef), "Note"),
        (ApiStreamEvent("note", .array(ApiTypeSchema.object(typeName: "Note", properties: [.string("text")]).asRef)), "Note"),
        (ApiStreamEvent("string", .string()), "String"),
        (ApiStreamEvent("list", .array(.int())), "List"),
        (ApiStreamEvent("boolean", .bool()), "Boolean"),
        (ApiStreamEvent("event"), "Event")
    ])
    func `event class names must not shadow generated or referenced types`(event: ApiStreamEvent, shadowedName: String) {
        let package = package(watch: watch(events: [event]))
        #expect(throws: KotlinGeneratorError.invalidOperation(
            operationName: "Watch",
            reason: "has event names that shadow generated or referenced types: [\"\(shadowedName)\"]",
        )) {
            try KotlinApiPackageGenerator(package: package).generatedFiles()
        }
    }

    @Test func `event stream operations return a cold flow decoded from the declared events`() throws {
        let notice = ApiTypeSchema.object(typeName: "Notice", properties: [.string("text")])
        let package = package(watch: watch(events: [ApiStreamEvent("posted", notice.asRef), ApiStreamEvent("heartbeat")]))
        let files = try KotlinApiPackageGenerator(package: package).generatedFiles()
        let service = try file("LiveFeedApi.kt", in: files)
        let operation = try file("WatchOperation.kt", in: files)

        #expect(service.contains("""
            @NativeCoroutines
            fun watch(request: WatchOperation.Request): Flow<WatchOperation.Event>
        """))
        #expect(service.contains("""
            override fun watch(request: WatchOperation.Request): Flow<WatchOperation.Event> =
                client
                    .eventStream(
                        request = request,
                        validStatusCodes = setOf(200),
                        decodeEvent = WatchOperation::decodeEvent,
                    ).map { it.event }
        """))
        #expect(service.contains("import kotlinx.coroutines.flow.Flow"))
        #expect(service.contains("import kotlinx.coroutines.flow.map"))
        #expect(operation.contains(#"accept = "text/event-stream","#))
        #expect(operation.contains("import kotlinx.serialization.serializer"))
        #expect(operation.contains("""
            suspend fun decodeEvent(
                event: ServerSentEvent,
                decoder: ServerSentEventDataDecoder,
            ): Event? =
                when (event.event) {
                    "posted" -> Event.Posted(decoder.decode(event.data, ApiResponseType<Notice>(typeName = "Notice", mimeType = "application/json", serializer = serializer())))
                    "heartbeat" -> Event.Heartbeat
                    else -> null
                }
        """))
    }

    @Test func `secured event streams resolve the api key when the flow is collected`() throws {
        let secured = ApiOperation.post(
            name: "watch",
            path: .relative("/watch"),
            security: .secured,
            request: nil,
            events: .eventStream(events: [ApiStreamEvent("heartbeat")]),
        )
        let service = try file("LiveFeedApi.kt", in: KotlinApiPackageGenerator(package: package(watch: secured)).generatedFiles())

        #expect(service.contains("""
            override fun watch(request: WatchOperation.Request): Flow<WatchOperation.Event> =
                flow {
                    val adaptedRequest = request.copy(apiKey = request.apiKey?.takeIf { it.isNotBlank() } ?: client.requireApiKey())
                    emitAll(
                        client
                            .eventStream(
                                request = adaptedRequest,
                                validStatusCodes = setOf(200),
                                decodeEvent = WatchOperation::decodeEvent,
                            ).map { it.event },
                    )
                }
        """))
        #expect(service.contains("import kotlinx.coroutines.flow.emitAll"))
        #expect(service.contains("import kotlinx.coroutines.flow.flow"))
    }

    @Test func `resumable event streams send last event id and yield stream messages`() throws {
        let resumable = ApiOperation.get(
            name: "watch",
            path: .relative("/watch"),
            security: .unsecured,
            parameters: [.query("channel", .string()).optional],
            events: .eventStream(resumable: true, events: [ApiStreamEvent("heartbeat")]),
        )
        let files = try KotlinApiPackageGenerator(package: package(watch: resumable)).generatedFiles()
        let service = try file("LiveFeedApi.kt", in: files)
        let operation = try file("WatchOperation.kt", in: files)

        #expect(operation.contains("""
            data class Request(
                val channel: String? = null,
                val lastEventId: String? = null,
            ) : ApiRequestConvertible {
        """))
        #expect(operation.contains(#"lastEventId?.takeIf { it.isNotEmpty() }?.let { values["Last-Event-ID"] = it }"#))
        #expect(service.contains("fun watch(request: WatchOperation.Request): Flow<StreamMessage<WatchOperation.Event>>"))
        #expect(service.contains("""
                        decodeEvent = WatchOperation::decodeEvent,
                    )
        """))
        #expect(service.contains("import com.example.api.StreamMessage"))
    }

    @Test func `resumable event streams reserve the last event id request property`() {
        let resumable = ApiOperation.get(
            name: "watch",
            path: .relative("/watch"),
            security: .unsecured,
            parameters: [.header("X-Last-Event-Id", .string(), propertyName: "lastEventId").optional],
            events: .eventStream(resumable: true, events: [ApiStreamEvent("heartbeat")]),
        )
        #expect(throws: KotlinGeneratorError.invalidOperation(operationName: "Watch", reason: "has a parameter named lastEventId, which resumable event streams reserve")) {
            try KotlinApiPackageGenerator(package: package(watch: resumable)).generatedFiles()
        }
    }

    @Test func `runtime streams events over ktor with its own server sent event parser`() {
        let runtime = KotlinRuntimeEmitter().kotlinCode(packageName: "com.example.api").toString()

        #expect(runtime.contains("""
        data class StreamMessage<out E>(
            val event: E,
            val id: String? = null,
        )
        """))
        #expect(runtime.contains("class ServerSentEventParser {"))
        #expect(runtime.contains("""
            fun <E : Any> eventStream(
                request: ApiRequestConvertible,
                validStatusCodes: Set<Int>,
                decodeEvent: suspend (event: ServerSentEvent, decoder: ServerSentEventDataDecoder) -> E?,
            ): Flow<StreamMessage<E>> =
                flow { throw UnsupportedOperationException("event streams need a RestClient that implements eventStream") }
        """))
        #expect(runtime.contains("override fun <E : Any> eventStream("))
        #expect(runtime.contains("channelFlow {"))
        #expect(runtime.contains("decodeEvent(event, dataDecoder)?.let { send(StreamMessage(it, event.id)) }"))
        #expect(runtime.contains("""
                    } catch (failure: Throwable) {
                        if (failure is ApiError) errorFlow.emit(failure)
                        // Closing instead of throwing delivers the events sent before the failure first.
                        close(failure)
                    }
                }.buffer(Channel.RENDEZVOUS)
        """))
        #expect(runtime.contains(".prepareRequest {"))
        #expect(runtime.contains("response.bodyAsChannel()"))
        #expect(runtime.contains("socketTimeoutMillis = HttpTimeoutConfig.INFINITE_TIMEOUT_MS"))
    }

    @Test func `runtime fails a stream that receives no bytes for the idle timeout`() {
        let runtime = KotlinRuntimeEmitter().kotlinCode(packageName: "com.example.api").toString()

        #expect(runtime.contains("private val eventStreamIdleTimeout: Duration = 60.seconds,"))
        #expect(runtime.contains("""
                                        val count =
                                            withTimeoutOrNull(eventStreamIdleTimeout) { channel.readAvailable(buffer, 0, buffer.size) }
                                                ?: throw SocketTimeoutException("Event stream received no data for $eventStreamIdleTimeout")
        """))
        #expect(runtime.contains("import io.ktor.client.network.sockets.SocketTimeoutException"))
        #expect(runtime.contains("import kotlinx.coroutines.withTimeoutOrNull"))
    }

    @Test func `runtime fails a stream whose response headers do not arrive within the idle timeout`() {
        let runtime = KotlinRuntimeEmitter().kotlinCode(packageName: "com.example.api").toString()

        #expect(runtime.contains("""
                            val headersTimeout =
                                launch {
                                    delay(eventStreamIdleTimeout)
                                    throw SocketTimeoutException("Event stream received no response headers for $eventStreamIdleTimeout")
                                }
        """))
        #expect(runtime.contains("""
                                }.execute { response ->
                                    headersTimeout.cancel()
        """))
        #expect(runtime.contains("import kotlinx.coroutines.coroutineScope"))
        #expect(runtime.contains("import kotlinx.coroutines.delay"))
        #expect(runtime.contains("import kotlinx.coroutines.launch"))
    }

    @Test func `standalone project runs android host tests against a local ktor server`() throws {
        let files = try KotlinApiPackageGenerator(package: package(watch: watch(events: [ApiStreamEvent("heartbeat")]))).generatedFiles()
        let moduleBuild = try #require(files.first { $0.relativePath == "generated-api/build.gradle.kts" }?.contents)
        let versionCatalog = try #require(files.first { $0.relativePath == "gradle/libs.versions.toml" }?.contents)

        #expect(moduleBuild.contains("""
                minSdk = 23
                withHostTest {}
            }
        """))
        #expect(moduleBuild.contains("""
                getByName("androidHostTest").dependencies {
                    implementation(libs.kotlin.test)
                    implementation(libs.kotlinx.coroutines.test)
                    implementation(libs.ktor.server.cio)
                    implementation(libs.ktor.server.websockets)
                }
        """))
        #expect(moduleBuild.contains("""
        tasks.withType<Test>().configureEach {
            systemProperty("io.ktor.client.statement.useEngineDispatcher", "true")
        }
        """))
        #expect(versionCatalog.contains(#"kotlin-test = { module = "org.jetbrains.kotlin:kotlin-test", version.ref = "kotlin" }"#))
        #expect(versionCatalog.contains(#"kotlinx-coroutines-test = { module = "org.jetbrains.kotlinx:kotlinx-coroutines-test", version.ref = "kotlinxCoroutines" }"#))
        #expect(versionCatalog.contains(#"ktor-server-cio = { module = "io.ktor:ktor-server-cio", version.ref = "ktor" }"#))
    }

    @Test func `kotlin multiplatform client validates event streams before generation`() {
        let package = package(watch: watch(events: []))
        #expect(throws: ApiEventStreamError.invalid(operationName: "Watch", violation: .noEvents)) {
            try KotlinApiPackageGenerator(package: package).generatedFiles()
        }
    }

    @Test func `kotlin multiplatform client ignores backend only event streams`() {
        let package = package(watch: watch(events: [ApiStreamEvent("heartbeat")]).backendOnly())
        #expect(throws: Never.self) {
            try KotlinApiPackageGenerator(package: package).generatedFiles()
        }
    }
}
