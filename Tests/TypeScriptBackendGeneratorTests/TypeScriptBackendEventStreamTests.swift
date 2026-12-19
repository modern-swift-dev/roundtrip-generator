import Foundation
import GeneratorModels
import Testing
import TypeScriptBackendGenerator

struct TypeScriptBackendEventStreamTests {
    private let delta = ApiTypeSchema.object(typeName: "Delta", properties: [.string("text_value", propertyName: "textValue")])

    private func watch(events: [ApiStreamEvent], resumable: Bool = false) -> ApiOperation {
        ApiOperation.get(name: "watch", path: .relative("/watch"), security: .unsecured, events: .eventStream(resumable: resumable, events: events))
    }

    private func package(watch: ApiOperation) -> ApiPackage {
        let status = ApiOperation.get(name: "status", path: .relative("/status"), security: .unsecured)
        return ApiPackage(name: "Streams", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Live", definitions: [ApiService(name: "Feed", operations: [status, watch], references: [delta])])
        ])
    }

    private func routes(_ package: ApiPackage) throws -> String {
        let files = try TypeScriptBackendApiPackageGenerator(package: package).generatedFiles()
        return try #require(files.first { $0.relativePath == "src/generated/routes.ts" }?.contents)
    }

    @Test func `express backend generates a discriminated event union keyed by mapped name`() throws {
        let routes = try routes(package(watch: watch(events: [
            ApiStreamEvent("tool_call", delta.asRef),
            ApiStreamEvent("row_ready", delta.asRef, propertyName: "rowReady"),
            ApiStreamEvent("heartbeat")
        ])))

        #expect(routes.contains("""
        export type LiveFeedWatchEvent =
            | { type: "toolCall"; data: Delta }
            | { type: "rowReady"; data: Delta }
            | { type: "heartbeat" };
        """))
        #expect(routes.contains(#"case "toolCall": return { event: "tool_call", data: stringifyJsonResponse(encodeDelta(event.data)) };"#))
        #expect(routes.contains(#"case "heartbeat": return { event: "heartbeat" };"#))
    }

    @Test func `express backend handlers return an async iterable of events and receive an abort signal`() throws {
        let routes = try routes(package(watch: watch(events: [ApiStreamEvent("heartbeat")])))

        #expect(routes
            .contains(
                #"export type LiveFeedWatchHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["liveFeedWatch"], void>, context: GeneratedHandlerContext<Integration, "unsecured">, signal: AbortSignal) => GeneratedHandlerOutput<{}, AsyncIterable<LiveFeedWatchEvent>>;"#
            ))
        #expect(routes.contains("const eventStreamController = createGeneratedEventStreamAbortController(response);"))
        #expect(routes.contains("await sendGeneratedEventStream(response, output, eventStreamController, eventStreamKeepAliveIntervalMs, encodeEvent_liveFeedWatch);"))
        #expect(routes.contains("eventStreamKeepAliveIntervalMs?: number;"))
    }

    @Test func `express backend passes the last event id to resumable handlers and accepts stream messages`() throws {
        let routes = try routes(package(watch: watch(events: [ApiStreamEvent("heartbeat")], resumable: true)))

        #expect(routes.contains("lastEventId?: string;"))
        #expect(routes.contains(#"readRequestParameter(request, "header", "Last-Event-ID")"#))
        #expect(routes.contains("GeneratedHandlerOutput<{}, AsyncIterable<StreamMessage<LiveFeedWatchEvent>>>"))
        #expect(routes.contains("return { ...encodeEvent_liveFeedWatch(message.event), id: message.id };"))
        #expect(routes.contains("await sendGeneratedEventStream(response, output, eventStreamController, eventStreamKeepAliveIntervalMs, encodeStreamMessage_liveFeedWatch);"))
    }

    @Test func `express backend rejects event data that needs an application schema binding`() {
        let external = ApiTypeSchema.reference(typeName: "External")
        let package = package(watch: watch(events: [ApiStreamEvent("external", external)]))
        #expect(throws: TypeScriptBackendGeneratorError.self) {
            try TypeScriptBackendApiPackageGenerator(package: package).generatedFiles()
        }
    }

    @Test func `express backend validates event streams before generation`() {
        let package = package(watch: watch(events: []))
        #expect(throws: ApiEventStreamError.invalid(operationName: "Watch", violation: .noEvents)) {
            try TypeScriptBackendApiPackageGenerator(package: package).generatedFiles()
        }
    }
}
