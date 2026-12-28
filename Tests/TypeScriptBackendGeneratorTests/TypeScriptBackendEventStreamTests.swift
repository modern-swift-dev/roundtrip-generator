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

    /// Route registration code is nested at varying depths, so compare it without indentation.
    private func unindented(_ source: String) -> String {
        source.split(separator: "\n", omittingEmptySubsequences: false)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .joined(separator: "\n")
    }

    @Test func `express backend generates a discriminated event union keyed by mapped name`() throws {
        let routes = try routes(package(watch: watch(events: [
            ApiStreamEvent("tool_call", delta.asRef),
            ApiStreamEvent("row_ready", delta.asRef, propertyName: "rowReady"),
            ApiStreamEvent("heartbeat")
        ])))

        #expect(routes.contains("""
        export type LiveFeedWatchEvent<Binding = {}> =
            | { type: "toolCall"; data: GeneratedEventDataValue<Binding, "toolCall", Models.Delta> }
            | { type: "rowReady"; data: GeneratedEventDataValue<Binding, "rowReady", Models.Delta> }
            | { type: "heartbeat" };
        """))
    }

    @Test func `express backend generates a zod codec for each event union over wire data`() throws {
        let routes = try routes(package(watch: watch(events: [
            ApiStreamEvent("tool_call", delta.asRef),
            ApiStreamEvent("sent_at", .date(), propertyName: "sentAt"),
            ApiStreamEvent("heartbeat")
        ])))

        #expect(routes.contains("""
        export const LiveFeedWatchEventWireSchema = lazySchema(() => z.discriminatedUnion("type", [
            z.object({
                type: z.literal("toolCall"),
                data: Models.DeltaWireSchema(),
            }),
            z.object({
                type: z.literal("sentAt"),
                data: z.string().refine((value) => isValidISODate(value)),
            }),
            z.object({
                type: z.literal("heartbeat"),
            })
        ]));
        """))
        #expect(routes.contains("""
        export function encodeLiveFeedWatchEvent(value: LiveFeedWatchEvent): z.output<ReturnType<typeof LiveFeedWatchEventWireSchema>> {
            switch (value.type) {
                case "toolCall":
                    return LiveFeedWatchEventWireSchema().parse({ type: value.type, data: Models.encodeUnvalidated_Delta(value.data) });
                case "sentAt":
                    return LiveFeedWatchEventWireSchema().parse({ type: value.type, data: serializeDate(value.data) });
                case "heartbeat":
                    return LiveFeedWatchEventWireSchema().parse({ type: value.type });
                default:
                    return LiveFeedWatchEventWireSchema().parse(value);
            }
        }
        """))
        #expect(routes.contains("""
        function encodeEvent_liveFeedWatch(event: LiveFeedWatchEvent): GeneratedEventFrame {
            const wire = encodeLiveFeedWatchEvent(event);
            switch (wire.type) {
                case "toolCall": return { event: "tool_call", data: stringifyJsonResponse(wire.data) };
                case "sentAt": return { event: "sent_at", data: stringifyJsonResponse(wire.data) };
                case "heartbeat": return { event: "heartbeat" };
            }
        }
        """))
    }

    @Test func `express backend handlers return an async iterable of events and receive an abort signal`() throws {
        let routes = try routes(package(watch: watch(events: [ApiStreamEvent("heartbeat")])))

        #expect(routes
            .contains(
                #"export type LiveFeedWatchHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["liveFeedWatch"], void>, context: GeneratedHandlerContext<Integration, "unsecured">, signal: AbortSignal) => GeneratedHandlerOutput<{}, AsyncIterable<LiveFeedWatchEvent<Bindings["liveFeedWatch"]>>>;"#
            ))
        #expect(routes.contains("const eventStreamController = createGeneratedEventStreamAbortController(response);"))
        #expect(routes
            .contains(
                "await sendGeneratedEventStream(response, output, eventStreamController, eventStreamKeepAliveIntervalMs, (event: LiveFeedWatchEvent<Bindings[\"liveFeedWatch\"]>) => encodeEvent_liveFeedWatch(bindEvent_liveFeedWatch(event)));"
            ))
        #expect(routes.contains("eventStreamKeepAliveIntervalMs?: number | undefined;"))
    }

    @Test func `express backend passes the last event id to resumable handlers and accepts stream messages`() throws {
        let routes = try routes(package(watch: watch(events: [ApiStreamEvent("heartbeat")], resumable: true)))

        #expect(routes.contains("lastEventId?: string | undefined;"))
        #expect(routes.contains(#"readRequestParameter(request, "header", "Last-Event-ID")"#))
        #expect(routes.contains(#"GeneratedHandlerOutput<{}, AsyncIterable<StreamMessage<LiveFeedWatchEvent<Bindings["liveFeedWatch"]>>>>"#))
        #expect(routes.contains("function encodeStreamMessage_liveFeedWatch<Event>(message: StreamMessage<Event>, bind: (event: Event) => LiveFeedWatchEvent): GeneratedEventFrame {"))
        #expect(routes.contains("return { ...encodeEvent_liveFeedWatch(bind(message.event)), id: message.id };"))
        #expect(routes
            .contains(
                "await sendGeneratedEventStream(response, output, eventStreamController, eventStreamKeepAliveIntervalMs, (message: StreamMessage<LiveFeedWatchEvent<Bindings[\"liveFeedWatch\"]>>) => encodeStreamMessage_liveFeedWatch(message, bindEvent_liveFeedWatch));"
            ))
    }

    @Test func `express backend applies application schema bindings to event data`() throws {
        let external = ApiTypeSchema.reference(typeName: "External", strict: false)
        let routes = try routes(package(watch: watch(events: [
            ApiStreamEvent("external", external),
            ApiStreamEvent("tool_call", delta.asRef),
            ApiStreamEvent("heartbeat")
        ])))

        #expect(routes.contains("    liveFeedWatch?: GeneratedEventStreamBinding<{ external: unknown; toolCall: Models.Delta }>;"))
        #expect(routes.contains(#"if (!bindings?.liveFeedWatch?.events?.["external"]) { throw new Error("Missing schema binding for liveFeedWatch event external"); }"#))
        #expect(!routes.contains(#"bindings?.liveFeedWatch?.events?.["toolCall"]) { throw"#))
        #expect(routes.contains("GeneratedHandlerOutput<{}, AsyncIterable<LiveFeedWatchEvent<Bindings[\"liveFeedWatch\"]>>>"))
        let binder = """
        const bindEvent_liveFeedWatch = (event: LiveFeedWatchEvent<Bindings["liveFeedWatch"]>): LiveFeedWatchEvent => {
            switch (event.type) {
                case "external": {
                    const binding = bindings?.liveFeedWatch?.events?.["external"];
                    return (binding ? { type: event.type, data: binding.parse(event.data) } : event) as LiveFeedWatchEvent;
                }
                case "toolCall": {
                    const binding = bindings?.liveFeedWatch?.events?.["toolCall"];
                    return (binding ? { type: event.type, data: binding.parse(event.data) } : event) as LiveFeedWatchEvent;
                }
                default:
                    return event as LiveFeedWatchEvent;
            }
        };
        """
        #expect(unindented(routes).contains(unindented(binder)))
        #expect(routes
            .contains(
                "await sendGeneratedEventStream(response, output, eventStreamController, eventStreamKeepAliveIntervalMs, (event: LiveFeedWatchEvent<Bindings[\"liveFeedWatch\"]>) => encodeEvent_liveFeedWatch(bindEvent_liveFeedWatch(event)));"
            ))
    }

    @Test func `express backend validates event streams before generation`() {
        let package = package(watch: watch(events: []))
        #expect(throws: ApiEventStreamError.invalid(operationName: "Watch", violation: .noEvents)) {
            try TypeScriptBackendApiPackageGenerator(package: package).generatedFiles()
        }
    }
}
