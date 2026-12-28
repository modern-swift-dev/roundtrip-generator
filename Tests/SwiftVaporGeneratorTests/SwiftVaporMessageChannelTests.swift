import Foundation
import GeneratorModels
import SwiftVaporGenerator
import Testing

struct SwiftVaporMessageChannelTests {
    private static let draft = ApiTypeSchema.object(typeName: "Draft", properties: [.string("text")])

    private func chat(
        parameters: [ApiParameter] = [],
        clientMessages: [ApiChannelMessage] = [ApiChannelMessage("say", Self.draft.asRef), ApiChannelMessage("typing")],
        serverMessages: [ApiChannelMessage],
    ) -> ApiOperation {
        ApiOperation.webSocket(
            name: "chat",
            path: .relative("/chat/{room_id}"),
            security: .secured,
            parameters: [.path("room_id", .string(), propertyName: "roomId")] + parameters,
            clientMessages: clientMessages,
            serverMessages: serverMessages,
        )
    }

    private func package(chat: ApiOperation) -> ApiPackage {
        let status = ApiOperation.get(name: "status", path: .relative("/status"), security: .unsecured)
        return ApiPackage(name: "Channels", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Live", definitions: [ApiService(name: "Rooms", operations: [status, chat], references: [Self.draft])])
        ])
    }

    private func generatedFile(_ path: String, for package: ApiPackage) throws -> String {
        let files = try SwiftVaporApiPackageGenerator(package: package).generatedFiles()
        return try #require(files.first { $0.relativePath == path }).contents
    }

    @Test func `vapor generates a client message enum decoded from wire names`() throws {
        let package = package(chat: chat(serverMessages: [ApiChannelMessage("message")]))

        let messages = try generatedFile("Sources/App/Generated/Messages/LiveRoomsChatOperationClientMessage.generated.swift", for: package)

        #expect(messages.contains("public enum LiveRoomsChatOperationClientMessage: Sendable {"))
        #expect(messages.contains("case say(LiveRoomsDraft)"))
        #expect(messages.contains("case typing\n"))
        #expect(messages.contains("extension LiveRoomsChatOperationClientMessage: GeneratedClientChannelMessage {"))
        #expect(messages.contains("public init?(generatedChannelFrame frame: String) throws {"))
        #expect(messages.contains("switch try GeneratedChannelFrame.type(of: frame) {"))
        #expect(messages.contains("case \"say\":"))
        #expect(messages.contains("self = try .say(GeneratedChannelFrame.data(of: frame, as: LiveRoomsDraft.self))"))
        #expect(messages.contains("case \"typing\":"))
        #expect(messages.contains("self = .typing"))
        #expect(messages.contains("return nil"))
    }

    @Test func `vapor generates a server message enum encoded with wire names`() throws {
        let package = package(chat: chat(serverMessages: [
            ApiChannelMessage("message", .string()),
            ApiChannelMessage("room_closing", propertyName: "roomClosing")
        ]))

        let messages = try generatedFile("Sources/App/Generated/Messages/LiveRoomsChatOperationServerMessage.generated.swift", for: package)

        #expect(messages.contains("public enum LiveRoomsChatOperationServerMessage: Sendable {"))
        #expect(messages.contains("case message(String)"))
        #expect(messages.contains("case roomClosing\n"))
        #expect(messages.contains("extension LiveRoomsChatOperationServerMessage: GeneratedServerChannelMessage {"))
        #expect(messages.contains("case let .message(data):"))
        #expect(messages.contains("try GeneratedChannelFrame.encode(type: \"message\", data: data)"))
        #expect(messages.contains("case .roomClosing:"))
        #expect(messages.contains("try GeneratedChannelFrame.encode(type: \"room_closing\")"))
    }

    @Test func `vapor services receive client messages and return server messages that the controller upgrades`() throws {
        let package = package(chat: chat(
            parameters: [.header("X-Client-Version", .string(), propertyName: "clientVersion").optional],
            serverMessages: [ApiChannelMessage("message")],
        ))

        let service = try generatedFile("Sources/App/Generated/Services/LiveRoomsService.generated.swift", for: package)
        let controller = try generatedFile("Sources/App/Generated/Controllers/LiveRoomsController.generated.swift", for: package)

        #expect(service.contains(
            "func chat(_ request: LiveRoomsChatOperationRequest, messages: AsyncThrowingStream<LiveRoomsChatOperationClientMessage, any Error>) async throws -> AsyncThrowingStream<LiveRoomsChatOperationServerMessage, any Error>",
        ))
        #expect(controller.contains("routes.on(.GET, .constant(\"chat\"), .parameter(\"room_id\"), use: chat)"))
        let channelLine = "let messageChannel = try GeneratedMessageChannel<LiveRoomsChatOperationClientMessage, LiveRoomsChatOperationServerMessage>(request: req)"
        let securityLine = "try await self.security.requireAuthorization(securityRequest)"
        let headerLine = "let clientVersion = GeneratedRequestValueParser.optionalString(requestHeaders[\"X-Client-Version\"])"
        let serviceLine = "let serviceResponse = try await self.service.chat(serviceRequest, messages: messageChannel.clientMessages)"
        let upgradeLine = "return messageChannel.upgrade(serverMessages: serviceResponse)"
        let lines = [channelLine, securityLine, headerLine, serviceLine, upgradeLine]
        let positions = try lines.map { line in try #require(controller.range(of: line), "missing \(line)").lowerBound }
        #expect(positions == positions.sorted())
    }

    @Test func `vapor generates the schemas carried by channel messages`() throws {
        let package = package(chat: chat(serverMessages: [ApiChannelMessage("message")]))

        let model = try generatedFile("Sources/App/Generated/Models/LiveRoomsDraft.generated.swift", for: package)

        #expect(model.contains("public struct LiveRoomsDraft"))
    }

    @Test func `vapor rejects message data that is not sendable`() {
        let session = ApiTypeSchema.object(typeName: "Session", properties: [.string("token")], isValueType: false)
        let package = package(chat: chat(serverMessages: [ApiChannelMessage("session", session.asRef)]))
        #expect(throws: ApiValidationError.self) {
            try SwiftVaporApiPackageGenerator(package: package).generatedFiles()
        }
    }

    @Test func `validates message channels before generation`() {
        let package = package(chat: chat(serverMessages: []))
        #expect(throws: ApiMessageChannelError.invalid(operationName: "Chat", violation: .noMessages(.server))) {
            try SwiftVaporApiPackageGenerator(package: package).generatedFiles()
        }
    }
}
