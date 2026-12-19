import Foundation
import GeneratorModels
import Testing
@testable import TypeScriptApiGenerator

struct TypeScriptEventStreamTests {
    private let delta = ApiTypeSchema.object(typeName: "Delta", properties: [.string("text")])

    private func watch(events: [ApiStreamEvent], resumable: Bool = false) -> ApiOperation {
        ApiOperation.get(
            name: "watch",
            path: .relative("/watch"),
            security: .unsecured,
            events: .eventStream(resumable: resumable, events: events),
        )
    }

    private func package(watch: ApiOperation) -> ApiPackage {
        let status = ApiOperation.get(name: "status", path: .relative("/status"), security: .unsecured)
        return ApiPackage(name: "Streams", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Live", definitions: [ApiService(name: "Feed", operations: [status, watch])])
        ])
    }

    private func generatedFile(_ name: String, package: ApiPackage, options: TypeScriptGeneratorOptions = .init()) throws -> String {
        let files = try TypeScriptApiPackageGenerator(package: package, options: options).generatedFiles()
        return try #require(files.first { $0.relativePath == "src/generated/\(name)" }?.contents)
    }

    @Test func `typescript client generates an event union keyed by mapped names`() throws {
        let operations = try generatedFile("operations.ts", package: package(watch: watch(events: [
            ApiStreamEvent("text_delta", delta.asRef, propertyName: "textDelta"),
            ApiStreamEvent("heartbeat")
        ])))

        #expect(operations.contains("""
        export type LiveFeedWatchEvent =
            | { type: "textDelta"; data: Models.Delta }
            | { type: "heartbeat" };
        """))
        #expect(operations.contains(#"case "text_delta":"#))
        #expect(operations.contains(#"return { type: "textDelta", data: (ModelCodecs.decodeDelta)(JSON.parse(serverSentEvent.data)) };"#))
        #expect(operations.contains(#"case "heartbeat":"#))
        #expect(operations.contains(#"return { type: "heartbeat" };"#))
        #expect(operations.contains(
            "watch(request: LiveFeedWatchRequest, signal?: AbortSignal): Promise<AsyncIterable<LiveFeedWatchEvent>>;"
        ))
        #expect(operations.contains(
            "return this.client.executeEventStream(buildLiveFeedWatchRequest(request), [200], decodeLiveFeedWatchEvent, signal);"
        ))
        #expect(operations.contains(#"accept: "text/event-stream""#))
    }

    @Test func `typescript client generates models for event data`() throws {
        let models = try generatedFile("models.ts", package: package(watch: watch(events: [ApiStreamEvent("delta", delta.asRef)])))

        #expect(models.contains("export interface Delta {"))
        #expect(models.contains("export function decodeDelta("))
    }

    @Test func `resumable streams accept a last event id and yield stream messages`() throws {
        let operations = try generatedFile("operations.ts", package: package(watch: watch(
            events: [ApiStreamEvent("delta", delta.asRef)],
            resumable: true,
        )))

        #expect(operations.contains("lastEventId?: string | null;"))
        #expect(operations.contains(#"appendQueryParameter(headers, "Last-Event-ID", request.lastEventId || undefined);"#))
        #expect(operations.contains(
            "watch(request: LiveFeedWatchRequest, signal?: AbortSignal): Promise<AsyncIterable<StreamMessage<LiveFeedWatchEvent>>>;"
        ))
        #expect(operations.contains("(serverSentEvent) => decodeStreamMessage(serverSentEvent, decodeLiveFeedWatchEvent)"))
    }

    @Test func `runtime parses server sent events and documents the fetch streaming requirement`() throws {
        let runtime = try generatedFile("runtime.ts", package: package(watch: watch(events: [ApiStreamEvent("heartbeat")])))

        #expect(runtime.contains("export interface StreamMessage<Event> {"))
        #expect(runtime.contains("async executeEventStream<T>("))
        #expect(runtime.contains("React Native"))
    }

    @Test func `tan stack query flavor skips event stream operations`() throws {
        let tanStack = try generatedFile(
            "tanstack-query.ts",
            package: package(watch: watch(events: [ApiStreamEvent("heartbeat")])),
            options: TypeScriptGeneratorOptions(flavor: .tanStackQuery),
        )

        #expect(tanStack.contains("liveFeedStatusQueryOptions"))
        #expect(!tanStack.contains("liveFeedWatch"))
        #expect(!tanStack.contains("LiveFeedWatchRequest"))
    }

    @Test func `request properties colliding with last event id are rejected`() {
        let operation = ApiOperation.get(
            name: "watch",
            path: .relative("/watch"),
            security: .unsecured,
            parameters: [.query("last_event_id", .string(), propertyName: "lastEventId")],
            events: .eventStream(resumable: true, events: [ApiStreamEvent("heartbeat")]),
        )
        #expect(throws: TypeScriptGeneratorError.invalidPackage(reason: "operation Watch has duplicate request property names")) {
            try TypeScriptApiPackageGenerator(package: package(watch: operation)).generatedFiles()
        }
    }

    @Test func `typescript client validates event streams before generation`() {
        let package = package(watch: watch(events: []))
        #expect(throws: ApiEventStreamError.invalid(operationName: "Watch", violation: .noEvents)) {
            try TypeScriptApiPackageGenerator(package: package).generatedFiles()
        }
    }

    @Test func `typescript client ignores backend only event streams`() {
        let package = package(watch: watch(events: [ApiStreamEvent("heartbeat")]).backendOnly())
        #expect(throws: Never.self) {
            try TypeScriptApiPackageGenerator(package: package).generatedFiles()
        }
    }
}
