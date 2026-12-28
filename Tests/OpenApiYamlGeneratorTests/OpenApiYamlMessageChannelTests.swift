import Foundation
import GeneratorModels
import OpenApiYamlGenerator
import Testing

struct OpenApiYamlMessageChannelTests {
    private func chat(serverMessages: [ApiChannelMessage]) -> ApiOperation {
        ApiOperation.webSocket(
            name: "chat",
            path: .relative("/chat"),
            security: .unsecured,
            clientMessages: [ApiChannelMessage("say")],
            serverMessages: serverMessages,
        )
    }

    private func package(chat: ApiOperation, references: [ApiTypeSchema] = []) -> ApiPackage {
        let status = ApiOperation.get(name: "status", path: .relative("/status"), security: .unsecured)
        return ApiPackage(name: "Channels", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Live", definitions: [ApiService(name: "Rooms", operations: [status, chat], references: references)])
        ])
    }

    @Test func `documents a message channel as a GET handshake that switches protocols without content`() throws {
        let package = package(chat: chat(serverMessages: [ApiChannelMessage("message")]))

        let yaml = try OpenApiYamlPackageGenerator(package: package).generatedFile().contents

        #expect(yaml.contains("""
          "/chat":
            get:
              operationId: "LiveRoomsChat"
              summary: "Chat"
        """))
        #expect(yaml.contains("""
              responses:
                "101":
                  description: "Switching Protocols"
        """))
    }

    @Test func `the handshake documents its security and its path, query and header parameters`() throws {
        let chat = ApiOperation.webSocket(
            name: "chat",
            path: .relative("/rooms/{room_id}/chat"),
            security: .secured,
            parameters: [
                .path("room_id", .string(), propertyName: "roomId"),
                .query("nickname", .string()).optional,
                .header("X-Client-Version", .string(), propertyName: "clientVersion").optional
            ],
            clientMessages: [ApiChannelMessage("typing")],
            serverMessages: [ApiChannelMessage("message")],
        )

        let yaml = try OpenApiYamlPackageGenerator(package: package(chat: chat)).generatedFile().contents

        #expect(yaml.contains("""
              security:
                -
                  apiKey: []
              parameters:
                -
                  name: "room_id"
                  in: "path"
                  required: true
                  schema:
                    type: "string"
                -
                  name: "nickname"
                  in: "query"
                  required: false
                  schema:
                    type: "string"
                -
                  name: "X-Client-Version"
                  in: "header"
                  required: false
                  schema:
                    type: "string"
              responses:
        """))
    }

    @Test func `the handshake references one oneOf schema per direction through x-websocket`() throws {
        let package = package(chat: chat(serverMessages: [ApiChannelMessage("message")]))

        let yaml = try OpenApiYamlPackageGenerator(package: package).generatedFile().contents

        #expect(yaml.contains("""
              x-websocket:
                clientMessages:
                  $ref: "#/components/schemas/LiveRoomsChatClientMessage"
                serverMessages:
                  $ref: "#/components/schemas/LiveRoomsChatServerMessage"
        """))
    }

    @Test func `each direction is a oneOf discriminated on type over one envelope per message`() throws {
        let draft = ApiTypeSchema.object(typeName: "Draft", properties: [.string("text")])
        let member = ApiTypeSchema.object(typeName: "Member", properties: [.string("nickname")])
        let chat = ApiOperation.webSocket(
            name: "chat",
            path: .relative("/chat"),
            security: .unsecured,
            clientMessages: [ApiChannelMessage("say", draft.asRef), ApiChannelMessage("typing")],
            serverMessages: [ApiChannelMessage("member_typing", member.asRef, propertyName: "memberTyping")],
        )

        let yaml = try OpenApiYamlPackageGenerator(package: package(chat: chat, references: [draft, member])).generatedFile().contents

        #expect(yaml.contains("""
            "LiveRoomsChatClientMessage":
              oneOf:
                -
                  $ref: "#/components/schemas/LiveRoomsChatClientSayMessage"
                -
                  $ref: "#/components/schemas/LiveRoomsChatClientTypingMessage"
              discriminator:
                propertyName: "type"
                mapping:
                  "say": "#/components/schemas/LiveRoomsChatClientSayMessage"
                  "typing": "#/components/schemas/LiveRoomsChatClientTypingMessage"
        """))
        #expect(yaml.contains("""
            "LiveRoomsChatClientSayMessage":
              type: "object"
              properties:
                type:
                  type: "string"
                  const: "say"
                data:
                  $ref: "#/components/schemas/Draft"
              required:
                - "type"
                - "data"
        """))
        #expect(yaml.contains("""
            "LiveRoomsChatClientTypingMessage":
              type: "object"
              properties:
                type:
                  type: "string"
                  const: "typing"
              required:
                - "type"
        """))
        #expect(yaml.contains("""
            "LiveRoomsChatServerMemberTypingMessage":
              type: "object"
              properties:
                type:
                  type: "string"
                  const: "member_typing"
                data:
                  $ref: "#/components/schemas/Member"
              required:
                - "type"
                - "data"
        """))
    }

    @Test func `message data schemas are emitted in components`() throws {
        let draft = ApiTypeSchema.object(typeName: "Draft", properties: [.string("text")])
        let chat = ApiOperation.webSocket(
            name: "chat",
            path: .relative("/chat"),
            security: .unsecured,
            clientMessages: [ApiChannelMessage("say", draft.asRef)],
            serverMessages: [ApiChannelMessage("message")],
        )

        let yaml = try OpenApiYamlPackageGenerator(package: package(chat: chat, references: [draft])).generatedFile().contents

        #expect(yaml.contains("""
            "Draft":
              type: "object"
              properties:
                "text":
                  type: "string"
        """))
    }

    @Test func `messages that differ in punctuation are named after their properties`() throws {
        let vote = ApiOperation.webSocket(
            name: "vote",
            path: .relative("/vote"),
            security: .unsecured,
            clientMessages: [ApiChannelMessage("+1", propertyName: "up"), ApiChannelMessage("-1", propertyName: "down")],
            serverMessages: [ApiChannelMessage("done")],
        )

        let yaml = try OpenApiYamlPackageGenerator(package: package(chat: vote)).generatedFile().contents

        #expect(yaml.contains("""
                mapping:
                  "+1": "#/components/schemas/LiveRoomsVoteClientUpMessage"
                  "-1": "#/components/schemas/LiveRoomsVoteClientDownMessage"
        """))
    }

    @Test func `validates message channels before generation`() {
        let package = package(chat: chat(serverMessages: []))
        #expect(throws: ApiMessageChannelError.invalid(operationName: "Chat", violation: .noMessages(.server))) {
            try OpenApiYamlPackageGenerator(package: package).generatedFiles()
        }
    }
}
