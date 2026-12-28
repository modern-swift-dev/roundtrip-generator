import Foundation
import GeneratorModels
import Testing
import TypeScriptBackendGenerator

struct TypeScriptBackendMessageChannelTests {
    private let draft = ApiTypeSchema.object(typeName: "Draft", properties: [.string("request_id", propertyName: "requestId")])

    private func chat(clientMessages: [ApiChannelMessage]? = nil, serverMessages: [ApiChannelMessage]) -> ApiOperation {
        ApiOperation.webSocket(
            name: "chat",
            path: .relative("/rooms/{room_id}/chat"),
            security: .secured,
            parameters: [.path("room_id", .string(), propertyName: "roomId")],
            clientMessages: clientMessages ?? [ApiChannelMessage("say", draft.asRef), ApiChannelMessage("typing")],
            serverMessages: serverMessages,
        )
    }

    private func package(chat: ApiOperation) -> ApiPackage {
        let status = ApiOperation.get(name: "status", path: .relative("/status"), security: .unsecured)
        return ApiPackage(name: "Channels", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Live", definitions: [ApiService(name: "Rooms", operations: [status, chat], references: [draft])])
        ])
    }

    private func files(_ package: ApiPackage) throws -> [TypeScriptBackendGeneratedTextFile] {
        try TypeScriptBackendApiPackageGenerator(package: package).generatedFiles()
    }

    private func file(_ path: String, of package: ApiPackage) throws -> String {
        try #require(files(package).first { $0.relativePath == path }?.contents)
    }

    private var serverMessages: [ApiChannelMessage] {
        [
            ApiChannelMessage("accepted", draft.asRef),
            ApiChannelMessage("member_typing", draft.asRef, propertyName: "memberTyping"),
            ApiChannelMessage("room_closing", propertyName: "roomClosing")
        ]
    }

    @Test func `express backend generates client and server message unions keyed by mapped name`() throws {
        let routes = try file("src/generated/routes.ts", of: package(chat: chat(serverMessages: serverMessages)))

        #expect(routes.contains("""
        export type LiveRoomsChatClientMessage =
            | { type: "say"; data: Models.Draft }
            | { type: "typing" };
        """))
        #expect(routes.contains("""
        export type LiveRoomsChatServerMessage =
            | { type: "accepted"; data: Models.Draft }
            | { type: "memberTyping"; data: Models.Draft }
            | { type: "roomClosing" };
        """))
    }

    @Test func `express backend decodes client messages by wire name and skips unknown types`() throws {
        let routes = try file("src/generated/routes.ts", of: package(chat: chat(
            clientMessages: [ApiChannelMessage("say_hello", draft.asRef, propertyName: "sayHello"), ApiChannelMessage("sent_at", .date())],
            serverMessages: serverMessages,
        )))

        #expect(routes.contains("""
        export function decodeLiveRoomsChatClientMessage(message: GeneratedChannelMessageEnvelope): LiveRoomsChatClientMessage | undefined {
            switch (message.type) {
                case "say_hello":
                    return { type: "sayHello", data: Models.decodeDraft(message.data) };
                case "sent_at":
                    return { type: "sentAt", data: parseDate(message.data) };
                default:
                    return undefined;
            }
        }
        """))
    }

    @Test func `express backend encodes server messages with a zod codec over wire names`() throws {
        let routes = try file("src/generated/routes.ts", of: package(chat: chat(serverMessages: serverMessages)))

        #expect(routes.contains("""
        export const LiveRoomsChatServerMessageWireSchema = lazySchema(() => z.discriminatedUnion("type", [
            z.object({
                type: z.literal("accepted"),
                data: Models.DraftWireSchema(),
            }),
            z.object({
                type: z.literal("member_typing"),
                data: Models.DraftWireSchema(),
            }),
            z.object({
                type: z.literal("room_closing"),
            })
        ]));
        """))
        #expect(routes.contains("""
        export function encodeLiveRoomsChatServerMessage(value: LiveRoomsChatServerMessage): z.output<ReturnType<typeof LiveRoomsChatServerMessageWireSchema>> {
            switch (value.type) {
                case "accepted":
                    return LiveRoomsChatServerMessageWireSchema().parse({ type: "accepted", data: Models.encodeUnvalidated_Draft(value.data) });
                case "memberTyping":
                    return LiveRoomsChatServerMessageWireSchema().parse({ type: "member_typing", data: Models.encodeUnvalidated_Draft(value.data) });
                case "roomClosing":
                    return LiveRoomsChatServerMessageWireSchema().parse({ type: "room_closing" });
                default:
                    throw new Error("Undeclared server message type");
            }
        }
        """))
    }

    @Test func `express backend handlers receive incoming client messages and return server messages`() throws {
        let routes = try file("src/generated/routes.ts", of: package(chat: chat(serverMessages: serverMessages)))

        #expect(routes.contains(
            #"export type LiveRoomsChatHandler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings["liveRoomsChat"], LiveRoomsChatInput>, context: GeneratedHandlerContext<Integration, "secured">, incoming: AsyncIterable<LiveRoomsChatClientMessage>, signal: AbortSignal) => GeneratedMaybePromise<AsyncIterable<LiveRoomsChatServerMessage>>;"#
        ))
        #expect(routes.contains("    liveRoomsChat?: GeneratedMessageChannelBinding;"))
        #expect(routes.contains("const messageChannels = createGeneratedMessageChannelServer(options?.messageChannels);"))
        #expect(routes.contains("messageChannels?: GeneratedMessageChannelOptions | undefined;"))
        #expect(routes.contains("router.get(\"/rooms/:room_id/chat\""))
    }

    @Test func `express backend adds ws only to packages with message channels`() throws {
        let withChannel = try files(package(chat: chat(serverMessages: serverMessages)))
        let packageJSON = try #require(withChannel.first { $0.relativePath == "package.json" }?.contents)
        let runtime = try #require(withChannel.first { $0.relativePath == "src/generated/runtime.ts" }?.contents)
        #expect(packageJSON.contains(#""ws": "^8.23.0""#))
        #expect(packageJSON.contains(#""@types/ws": "^8.18.1""#))
        #expect(runtime.contains("export function attachGeneratedWebSockets("))

        let withoutChannel = try files(ApiPackage(name: "Plain", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Live", definitions: [ApiService(name: "Rooms", operations: [
                ApiOperation.get(name: "status", path: .relative("/status"), security: .unsecured)
            ])])
        ]))
        #expect(try #require(withoutChannel.first { $0.relativePath == "package.json" }?.contents).contains("\"ws\"") == false)
        #expect(try #require(withoutChannel.first { $0.relativePath == "src/generated/runtime.ts" }?.contents).contains("attachGeneratedWebSockets") == false)
    }

    @Test func `express backend rejects channel messages whose data needs a schema binding`() {
        let package = package(chat: chat(serverMessages: [ApiChannelMessage("external", .reference(typeName: "External", strict: false))]))
        #expect(throws: TypeScriptBackendGeneratorError.invalidPackage(
            reason: "operation Chat has a channel message whose data needs a schema binding, which message channels do not support",
        )) {
            try TypeScriptBackendApiPackageGenerator(package: package).generatedFiles()
        }
    }

    @Test func `validates message channels before generation`() {
        let package = package(chat: chat(serverMessages: []))
        #expect(throws: ApiMessageChannelError.invalid(operationName: "Chat", violation: .noMessages(.server))) {
            try TypeScriptBackendApiPackageGenerator(package: package).generatedFiles()
        }
    }
}
