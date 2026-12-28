import Foundation
import GeneratorModels
import Testing
import TypeScriptApiGenerator

struct TypeScriptMessageChannelTests {
    private let draft = ApiTypeSchema.object(typeName: "Draft", properties: [.string("request_id", propertyName: "requestId")])

    private func chat(serverMessages: [ApiChannelMessage]) -> ApiOperation {
        ApiOperation.webSocket(
            name: "chat",
            path: .relative("/rooms/{room_id}/chat"),
            security: .secured,
            parameters: [.path("room_id", .string(), propertyName: "roomId")],
            clientMessages: [ApiChannelMessage("say_hello", draft.asRef, propertyName: "sayHello"), ApiChannelMessage("typing")],
            serverMessages: serverMessages,
        )
    }

    private var serverMessages: [ApiChannelMessage] {
        [
            ApiChannelMessage("member_typing", draft.asRef, propertyName: "memberTyping"),
            ApiChannelMessage("room_closing", propertyName: "roomClosing")
        ]
    }

    private func package(chat: ApiOperation) -> ApiPackage {
        let status = ApiOperation.get(name: "status", path: .relative("/status"), security: .unsecured)
        return ApiPackage(name: "Channels", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Live", definitions: [ApiService(name: "Rooms", operations: [status, chat], references: [draft])])
        ])
    }

    private func file(_ name: String, options: TypeScriptGeneratorOptions = .init()) throws -> String {
        let files = try TypeScriptApiPackageGenerator(package: package(chat: chat(serverMessages: serverMessages)), options: options).generatedFiles()
        return try #require(files.first { $0.relativePath == "src/generated/\(name)" }?.contents)
    }

    @Test func `generates client and server message unions keyed by mapped name`() throws {
        let operations = try file("operations.ts")

        #expect(operations.contains("""
        export type LiveRoomsChatClientMessage =
            | { type: "sayHello"; data: Models.Draft }
            | { type: "typing" };
        """))
        #expect(operations.contains("""
        export type LiveRoomsChatServerMessage =
            | { type: "memberTyping"; data: Models.Draft }
            | { type: "roomClosing" };
        """))
    }

    @Test func `encodes client messages and decodes server messages by wire name`() throws {
        let operations = try file("operations.ts")

        #expect(operations.contains("""
        function encodeLiveRoomsChatClientMessage(message: LiveRoomsChatClientMessage): ChannelMessageEnvelope {
            switch (message.type) {
                case "sayHello":
                    return { type: "say_hello", data: ModelCodecs.encodeDraft(message.data) };
                case "typing":
                    return { type: "typing" };
                default:
                    throw new TypeError("Undeclared client message type");
            }
        }
        """))
        #expect(operations.contains("""
        function decodeLiveRoomsChatServerMessage(message: ChannelMessageEnvelope): LiveRoomsChatServerMessage | undefined {
            switch (message.type) {
                case "member_typing":
                    return { type: "memberTyping", data: (ModelCodecs.decodeDraft)(checkChannelMessageData(message, ModelCodecs.checkDraft)) };
                case "room_closing":
                    return { type: "roomClosing" };
                default:
                    return undefined;
            }
        }
        """))
        #expect(try file("models.ts").contains("export function checkDraft("))
    }

    @Test func `operation resolves to a message channel and accepts an abort signal`() throws {
        let operations = try file("operations.ts")

        #expect(operations.contains(
            "chat(request: LiveRoomsChatRequest, signal?: AbortSignal): Promise<MessageChannel<LiveRoomsChatClientMessage, LiveRoomsChatServerMessage>>;"
        ))
        #expect(operations.contains(
            "return this._client.openMessageChannel(buildLiveRoomsChatRequest(adaptedRequest), encodeLiveRoomsChatClientMessage, decodeLiveRoomsChatServerMessage, signal);"
        ))
    }

    @Test func `generates no TanStack Query helper for message channels`() throws {
        let tanStackQuery = try file("tanstack-query.ts", options: TypeScriptGeneratorOptions(flavor: .tanStackQuery))

        #expect(tanStackQuery.contains("Status"))
        #expect(!tanStackQuery.contains("Chat"))
    }

    @Test func `validates message channels before generation`() {
        let package = package(chat: chat(serverMessages: []))
        #expect(throws: ApiMessageChannelError.invalid(operationName: "Chat", violation: .noMessages(.server))) {
            try TypeScriptApiPackageGenerator(package: package).generatedFiles()
        }
    }

    @Test func `ignores backend only message channels`() throws {
        let package = package(chat: chat(serverMessages: serverMessages).backendOnly())
        let files = try TypeScriptApiPackageGenerator(package: package).generatedFiles()
        let operations = try #require(files.first { $0.relativePath == "src/generated/operations.ts" }?.contents)
        #expect(!operations.contains("Chat"))
    }
}
