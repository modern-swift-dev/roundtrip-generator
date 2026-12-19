import Foundation
import GeneratorModels
import KotlinSpringBootGenerator
import Testing

struct KotlinSpringBootEventStreamTests {
    private func watch(events: [ApiStreamEvent]) -> ApiOperation {
        ApiOperation.get(name: "watch", path: .relative("/watch"), security: .unsecured, events: .eventStream(events: events))
    }

    private func package(watch: ApiOperation) -> ApiPackage {
        let status = ApiOperation.get(name: "status", path: .relative("/status"), security: .unsecured)
        return ApiPackage(name: "Streams", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Live", definitions: [ApiService(name: "Feed", operations: [status, watch])])
        ])
    }

    private func file(_ suffix: String, in package: ApiPackage) throws -> String {
        let files = try KotlinSpringBootApiPackageGenerator(package: package).generatedFiles()
        return try #require(files.first { $0.relativePath.hasSuffix(suffix) }).contents
    }

    @Test func `event stream generates a serializable sealed event type keyed by wire name`() throws {
        let row = ApiTypeSchema.object(typeName: "Row", properties: [.int64("index")])
        let package = package(watch: watch(events: [
            ApiStreamEvent("row_ready", row.asRef, propertyName: "rowReady"),
            ApiStreamEvent("heartbeat")
        ]))
        let event = try file("/live/feed/LiveFeedWatchEvent.kt", in: package)
        #expect(event.contains("import com.example.api.live.feed.models.Row"))
        #expect(event.contains("""
        @Serializable
        sealed interface LiveFeedWatchEvent : GeneratedStreamEvent {
            @Serializable
            @SerialName("row_ready")
            data class RowReady(
                val data: Row,
            ) : LiveFeedWatchEvent

            @Serializable
            @SerialName("heartbeat")
            data object Heartbeat : LiveFeedWatchEvent

            override fun toWireEvent(json: Json): GeneratedWireEvent =
                when (this) {
                    is RowReady -> GeneratedWireEvent("row_ready", json.encodeToJsonElement(serializer<Row>(), data))
                    is Heartbeat -> GeneratedWireEvent("heartbeat")
                }
        }
        """))
        _ = try file("/live/feed/models/Row.kt", in: package)
    }

    @Test func `required properties with a default are always encoded so clients receive them`() throws {
        let row = ApiTypeSchema.object(typeName: "Row", properties: [
            .string("title", initialValue: "Untitled"),
            .int("count", initialValue: 1, required: false)
        ])
        let package = package(watch: watch(events: [ApiStreamEvent("added", row.asRef)]))
        let model = try file("/live/feed/models/Row.kt", in: package)
        #expect(model.contains("import kotlinx.serialization.EncodeDefault"))
        #expect(model.contains("@OptIn(ExperimentalSerializationApi::class)\n@Serializable"))
        #expect(model.contains("    @EncodeDefault\n    val title: String = \"Untitled\","))
        #expect(model.contains("    val count: Int? = null,"))
        #expect(!model.contains("@EncodeDefault\n    val count"))
    }

    @Test func `binary event data is encoded as base64 like binary model properties`() throws {
        let package = package(watch: watch(events: [ApiStreamEvent("chunk", .binary)]))
        let event = try file("/live/feed/LiveFeedWatchEvent.kt", in: package)
        #expect(event.contains("import com.example.api.ByteArrayBase64Serializer"))
        #expect(event.contains("""
            data class Chunk(
                @Serializable(with = ByteArrayBase64Serializer::class)
                val data: ByteArray,
            ) : LiveFeedWatchEvent
        """))
        #expect(event.contains(
            #"is Chunk -> GeneratedWireEvent("chunk", json.encodeToJsonElement(ByteArrayBase64Serializer, data))"#,
        ))
    }

    @Test func `event stream service returns a flow of events and the controller streams it`() throws {
        let package = package(watch: watch(events: [ApiStreamEvent("heartbeat")]))
        let service = try file("/live/feed/LiveFeedService.kt", in: package)
        #expect(service.contains("import kotlinx.coroutines.flow.Flow"))
        #expect(service.contains("suspend fun watch(request: LiveFeedWatchRequest): GeneratedResponse<Flow<LiveFeedWatchEvent>>"))

        let controller = try file("/live/feed/LiveFeedController.kt", in: package)
        #expect(controller.contains("private val eventStreams: GeneratedEventStreamEncoder,"))
        #expect(controller.contains("import org.springframework.web.servlet.mvc.method.annotation.SseEmitter"))
        #expect(controller.contains("@GetMapping(\"/watch\", produces = [MediaType.TEXT_EVENT_STREAM_VALUE])"))
        #expect(controller.contains("suspend fun watch(servletRequest: HttpServletRequest): ResponseEntity<SseEmitter> {"))
        #expect(controller.contains(
            "return eventStreams.events(serviceResponse, validStatusCodes = setOf(200))",
        ))
    }

    @Test func `controllers without event streams do not depend on the event stream encoder`() throws {
        let package = package(watch: watch(events: [ApiStreamEvent("heartbeat")]))
        let status = ApiService(name: "Status", operations: [.get(name: "ping", path: .relative("/ping"), security: .unsecured)])
        let withStatus = ApiPackage(name: "Streams", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: package.modules + [
            ApiModule(name: "Health", definitions: [status])
        ])
        #expect(try !file("/health/status/HealthStatusController.kt", in: withStatus).contains("GeneratedEventStreamEncoder"))
    }

    @Test func `resumable event stream passes the last event id and accepts stream messages`() throws {
        let watch = ApiOperation.get(
            name: "watch", path: .relative("/watch"), security: .secured,
            events: .eventStream(resumable: true, events: [ApiStreamEvent("heartbeat")]),
        )
        let package = package(watch: watch)
        let request = try file("/live/feed/LiveFeedWatchRequest.kt", in: package)
        #expect(request.contains("val lastEventId: String?,"))

        let service = try file("/live/feed/LiveFeedService.kt", in: package)
        #expect(service.contains("import com.example.api.StreamMessage"))
        #expect(service.contains(
            "suspend fun watch(request: LiveFeedWatchRequest): GeneratedResponse<Flow<StreamMessage<LiveFeedWatchEvent>>>",
        ))

        let controller = try file("/live/feed/LiveFeedController.kt", in: package)
        #expect(controller.contains("@RequestHeader(\"Last-Event-ID\", required = false) lastEventId: String? = null,"))
        #expect(controller.contains("lastEventId = lastEventId,"))
        #expect(controller.contains(
            "return eventStreams.messages(serviceResponse, validStatusCodes = setOf(200))",
        ))
        let security = try #require(controller.range(of: "security.requireAuthorization(securityRequest)"))
        let call = try #require(controller.range(of: "service.watch(serviceRequest)"))
        #expect(security.lowerBound < call.lowerBound)
    }

    @Test func `resumable event stream rejects a parameter named like the last event id`() {
        let watch = ApiOperation.get(
            name: "watch", path: .relative("/watch"), security: .unsecured,
            parameters: [.query("lastEventId", .string()).optional],
            events: .eventStream(resumable: true, events: [ApiStreamEvent("heartbeat")]),
        )
        #expect(throws: KotlinSpringBootGeneratorError.invalidOperation(
            operationName: "Watch",
            reason: #"has parameter names that collide with generated controller parameters: ["lastEventId"]"#,
        )) {
            try KotlinSpringBootApiPackageGenerator(package: package(watch: watch)).generatedFiles()
        }
    }

    @Test func `runtime streams events into an sse emitter with a configurable keep alive`() throws {
        let runtime = try file("/ApiRuntime.kt", in: package(watch: watch(events: [ApiStreamEvent("heartbeat")])))
        #expect(runtime.contains("data class StreamMessage<out E>("))
        #expect(runtime.contains("class GeneratedEventStreamEncoder("))
        #expect(runtime.contains("@Value(\"\\${generated.event-streams.keep-alive-interval:15s}\")"))
        #expect(runtime.contains("SseEmitter(0L)"))
    }

    @Test func `spring boot validates event streams before generation`() {
        let package = package(watch: watch(events: []))
        #expect(throws: ApiEventStreamError.invalid(operationName: "Watch", violation: .noEvents)) {
            try KotlinSpringBootApiPackageGenerator(package: package).generatedFiles()
        }
    }

    @Test func `event class named after its own data type is rejected before generation`() {
        let progress = ApiTypeSchema.object(typeName: "ReportProgress", properties: [.int64("percent")])
        #expect(throws: KotlinSpringBootGeneratorError.invalidOperation(
            operationName: "Watch",
            reason: #"has event names that shadow generated or referenced types: ["ReportProgress"]"#,
        )) {
            try KotlinSpringBootApiPackageGenerator(package: package(watch: watch(events: [
                ApiStreamEvent("report_progress", progress.asRef, propertyName: "reportProgress")
            ]))).generatedFiles()
        }
    }

    @Test func `event class named after its own event interface is rejected before generation`() {
        #expect(throws: KotlinSpringBootGeneratorError.invalidOperation(
            operationName: "Watch",
            reason: #"has event names that shadow generated or referenced types: ["LiveFeedWatchEvent"]"#,
        )) {
            try KotlinSpringBootApiPackageGenerator(package: package(watch: watch(events: [
                ApiStreamEvent("live_feed_watch_event", propertyName: "liveFeedWatchEvent")
            ]))).generatedFiles()
        }
    }

    @Test func `event class named after a built-in type its data refers to is rejected before generation`() {
        #expect(throws: KotlinSpringBootGeneratorError.invalidOperation(
            operationName: "Watch",
            reason: #"has event names that shadow generated or referenced types: ["String"]"#,
        )) {
            try KotlinSpringBootApiPackageGenerator(package: package(watch: watch(events: [
                ApiStreamEvent("text", ApiTypeSchema.string(), propertyName: "string")
            ]))).generatedFiles()
        }
    }
}
