import Foundation
import GeneratorModels
import Testing

struct ApiMessageChannelTests {
    private let draft = ApiTypeSchema.object(typeName: "Draft", properties: [.string("text")])
    private let chatMessage = ApiTypeSchema.object(typeName: "ChatMessage", properties: [.string("text")])

    @Test func `web socket shorthand declares a get handshake accepting 101`() throws {
        let operation = ApiOperation.webSocket(
            name: "chat",
            path: .relative("/rooms/{roomId}/chat"),
            parameters: [.path("roomId", .string())],
        ) {
            ApiChannelMessage("say", draft.asRef)
            ApiChannelMessage("typing")
        } serverMessages: {
            ApiChannelMessage("message", chatMessage.asRef)
            ApiChannelMessage("member_typing", propertyName: "memberTyping")
        }

        let channel = try #require(operation.response.messageChannel)
        #expect(operation.name == "Chat")
        #expect(operation.method == .get)
        #expect(operation.request.dataType == nil)
        #expect(operation.acceptableStatuses == [101])
        #expect(operation.security == .secured)
        #expect(channel.clientMessages.map(\.rawName) == ["say", "typing"])
        #expect(channel.clientMessages.map(\.dataType) == [draft.asRef, nil])
        #expect(channel.serverMessages.map(\.rawName) == ["message", "member_typing"])
        #expect(channel.serverMessages.map(\.propertyName) == ["message", "memberTyping"])
        #expect(operation.response.dataTypes == [draft.asRef, chatMessage.asRef])
    }

    @Test func `web socket shorthand accepts message arrays`() throws {
        let operation = ApiOperation.webSocket(
            name: "chat",
            path: .relative("/chat"),
            security: .unsecured,
            clientMessages: [ApiChannelMessage("say", draft.asRef)],
            serverMessages: [ApiChannelMessage("message", chatMessage.asRef)],
        )

        let channel = try #require(operation.response.messageChannel)
        #expect(operation.security == .unsecured)
        #expect(channel.clientMessages.map(\.rawName) == ["say"])
        #expect(channel.serverMessages.map(\.rawName) == ["message"])
    }

    @Test func `adapting the response leaves a message channel unchanged`() throws {
        let operation = ApiOperation.webSocket(
            name: "chat",
            path: .relative("/chat"),
            clientMessages: [ApiChannelMessage("say", draft.asRef)],
            serverMessages: [ApiChannelMessage("message", chatMessage.asRef)],
        )

        let adapted = operation.adaptingResponse { _ in draft.asRef }

        let channel = try #require(adapted.response.messageChannel)
        #expect(channel.serverMessages.map(\.dataType) == [chatMessage.asRef])
    }

    @Test func `client projection keeps schemas used by client message channels`() {
        let shared = ApiTypeSchema.object(typeName: "Shared", properties: [.string("name")])
        let backendOnly = ApiTypeSchema.object(typeName: "BackendOnly", properties: [.string("name")])
        let chat = ApiOperation.webSocket(
            name: "chat",
            path: .relative("/chat"),
            security: .unsecured,
            clientMessages: [ApiChannelMessage("say", shared.asRef)],
            serverMessages: [ApiChannelMessage("message")],
        )
        let audit = ApiOperation.webSocket(
            name: "audit",
            path: .relative("/audit"),
            security: .unsecured,
            clientMessages: [ApiChannelMessage("subscribe")],
            serverMessages: [ApiChannelMessage("update", shared.asRef), ApiChannelMessage("entry", backendOnly.asRef)],
        ).backendOnly()
        let package = ApiPackage(name: "Channels", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Live", definitions: [ApiService(name: "Rooms", operations: [chat, audit])])
        ], references: [shared, backendOnly])

        let projected = package.clientAudiencePackage

        #expect(projected.modules[0].definitions[0].operations.map(\.name) == [chat.name])
        #expect(projected.references.compactMap(\.uuid) == [shared].compactMap(\.uuid))
    }
}
