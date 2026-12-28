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

    private func package(watch: ApiOperation, references: [ApiTypeSchema] = []) -> ApiPackage {
        let status = ApiOperation.get(name: "status", path: .relative("/status"), security: .unsecured)
        return ApiPackage(name: "Streams", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Live", definitions: [ApiService(name: "Feed", operations: [status, watch], references: [delta] + references)])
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
        #expect(operations.contains(#"return { type: "textDelta", data: ModelCodecs.decodeDelta(parseEventData(serverSentEvent, ModelCodecs.checkDelta)) };"#))
        #expect(operations.contains(#"case "heartbeat":"#))
        #expect(operations.contains(#"return { type: "heartbeat" };"#))
        #expect(operations.contains(
            "watch(request: LiveFeedWatchRequest, signal?: AbortSignal): Promise<AsyncIterable<LiveFeedWatchEvent>>;"
        ))
        #expect(operations.contains(
            "return this._client.executeEventStream(buildLiveFeedWatchRequest(request), [200], decodeLiveFeedWatchEvent, signal);"
        ))
        #expect(operations.contains(#"accept: "text/event-stream""#))
    }

    @Test func `typescript client generates models for event data`() throws {
        let models = try generatedFile("models.ts", package: package(watch: watch(events: [ApiStreamEvent("delta", delta.asRef)])))

        #expect(models.contains("export interface Delta {"))
        #expect(models.contains("export function decodeDelta("))
    }

    @Test func `typescript client checks the structure of event data types before decoding them`() throws {
        let status = ApiTypeSchema.stringEnum(typeName: "Status", values: [(name: "open", rawName: "open")])
        let item = ApiTypeSchema.object(typeName: "Item", properties: [.int64("size")])
        let update = ApiTypeSchema.object(typeName: "Update", properties: [
            .string("title_text", propertyName: "title"),
            .date("sent_at").optional,
            .bool("pinned").omittable,
            .ref("status", of: status),
            .arrayOfRef("items", of: item),
            .keyedByString("labels", valueOptional: true),
            .uuid("hidden").unpublished
        ])
        let models = try generatedFile("models.ts", package: package(watch: watch(events: [ApiStreamEvent("update", update.asRef)]), references: [status, item, update]))

        #expect(models.contains("""
        export function checkUpdate(value: unknown, path: string): void {
            runtime.checkJsonObject(value, path, {
                "title_text": runtime.checkJsonString,
                "sent_at": runtime.checkJsonNullable(runtime.checkJsonString),
                "pinned": runtime.checkJsonOptional(runtime.checkJsonBoolean),
                "status": runtime.checkJsonString,
                "items": runtime.checkJsonArray(checkItem),
                "labels": runtime.checkJsonMap(runtime.checkJsonNullable(runtime.checkJsonString)),
            });
        }
        """))
        #expect(models.contains("""
        export function checkItem(value: unknown, path: string): void {
            runtime.checkJsonObject(value, path, {
                "size": runtime.checkJsonNumber,
            });
        }
        """))
    }

    @Test func `typescript client checks only types used as event data`() throws {
        let other = ApiTypeSchema.object(typeName: "Other", properties: [.string("name")])
        let status = ApiOperation.get(name: "status", path: .relative("/status"), security: .unsecured, response: other.asRef)
        let package = ApiPackage(name: "Streams", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Live", definitions: [ApiService(name: "Feed", operations: [
                status,
                watch(events: [ApiStreamEvent("delta", delta.asRef), ApiStreamEvent("names", .array(.string()))])
            ], references: [delta, other])])
        ])
        let models = try generatedFile("models.ts", package: package)
        let operations = try generatedFile("operations.ts", package: package)

        #expect(models.contains("export function checkDelta("))
        #expect(!models.contains("export function checkOther("))
        #expect(operations.contains(
            #"data: ((parseEventData(serverSentEvent, checkJsonArray(checkJsonString)) ?? []) as unknown[]).map((item) => String(item)) };"#
        ))
    }

    @Test func `typescript client checks dynamic event data by discriminator`() throws {
        let payload = ApiTypeSchema.object(typeName: "Payload", properties: [.string("value")])
        let envelope = ApiTypeSchema.dynamicObject(
            typeName: "Envelope",
            objectTypePropertyName: "kind",
            objectDataPropertyName: "payload",
            alternateObjectDataPropertyName: "data",
            objectTypes: [(objectTypeName: "Message", objectTypeRawName: "message", objectType: payload.asRef)],
            supportGarbage: true,
            extraProperties: [.bool("visible", required: false)],
        )
        let models = try generatedFile("models.ts", package: package(watch: watch(events: [ApiStreamEvent("envelope", envelope.asRef)]), references: [payload, envelope]))

        #expect(models.contains("""
        export function checkEnvelope(value: unknown, path: string): void {
            const object = runtime.checkJsonObject(value, path, {});
            switch (object["kind"]) {
                case "message":
                    checkPayload(object["payload"] ?? object["data"], path + ".payload");
                    break;
                default:
                    // Unknown discriminators are left to the decoder.
                    return;
            }
            runtime.checkJsonObject(value, path, {
                "visible": runtime.checkJsonNullable(runtime.checkJsonBoolean),
            });
        }
        """))
        #expect(models.contains("export function checkPayload("))
    }

    @Test func `resumable streams accept a last event id and yield stream messages`() throws {
        let operations = try generatedFile("operations.ts", package: package(watch: watch(
            events: [ApiStreamEvent("delta", delta.asRef)],
            resumable: true,
        )))

        #expect(operations.contains("lastEventId?: string | null | undefined;"))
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
        #expect(runtime.contains("export function parseEventData(serverSentEvent: ServerSentEvent, check: JsonCheck): unknown {"))
        #expect(runtime.contains("export function checkJsonObject("))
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
