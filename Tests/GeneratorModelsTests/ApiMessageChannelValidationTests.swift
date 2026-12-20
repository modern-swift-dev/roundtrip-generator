import Foundation
import GeneratorModels
import Testing

struct ApiMessageChannelValidationTests {
    private let draft = ApiTypeSchema.object(typeName: "Draft", properties: [.string("text")])

    private func package(_ operations: ApiOperation...) -> ApiPackage {
        ApiPackage(name: "Channels", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Live", definitions: [ApiService(name: "Rooms", operations: operations)])
        ], references: [draft])
    }

    private func chat(
        parameters: [ApiParameter] = [],
        clientMessages: [ApiChannelMessage] = [ApiChannelMessage("say")],
        serverMessages: [ApiChannelMessage] = [ApiChannelMessage("message")],
    ) -> ApiOperation {
        .webSocket(name: "chat", path: .relative("/chat"), parameters: parameters, clientMessages: clientMessages, serverMessages: serverMessages)
    }

    private func channelOperation(
        method: HttpMethod = .get,
        request: ApiRequestBody = .none,
        acceptableStatuses: [Int] = [101],
        successResponses: [ApiSuccessResponse] = [],
        publicErrors: [ApiPublicError] = [],
    ) -> ApiOperation {
        ApiOperation(
            name: "Chat",
            method: method,
            path: .relative("/chat"),
            security: .secured,
            parameters: [],
            request: request,
            response: .messageChannel(ApiMessageChannel(clientMessages: [ApiChannelMessage("say")], serverMessages: [ApiChannelMessage("message")])),
            acceptableStatuses: acceptableStatuses,
            successResponses: successResponses,
            publicErrors: publicErrors,
            extraImports: [],
        )
    }

    private func expect(_ violation: ApiMessageChannelViolation, for operation: ApiOperation, sourceLocation: SourceLocation = #_sourceLocation) {
        #expect(throws: ApiMessageChannelError.invalid(operationName: operation.name, violation: violation), sourceLocation: sourceLocation) {
            try package(operation).validateMessageChannels()
        }
    }

    @Test func `a well formed message channel is valid`() {
        let operation = chat(
            parameters: [.path("roomId", .string()), .query("since", .int64()).optional],
            clientMessages: [ApiChannelMessage("say", draft.asRef), ApiChannelMessage("typing")],
            serverMessages: [ApiChannelMessage("message", draft.asRef), ApiChannelMessage("typing"), ApiChannelMessage("member_left", propertyName: "memberLeft")],
        )

        #expect(throws: Never.self) {
            try package(operation).validateMessageChannels()
        }
    }

    @Test func `the same wire name may be used in both directions`() {
        let operation = chat(clientMessages: [ApiChannelMessage("typing")], serverMessages: [ApiChannelMessage("typing", draft.asRef)])

        #expect(throws: Never.self) {
            try package(operation).validateMessageChannels()
        }
    }

    @Test func `each direction must declare messages`() {
        expect(.noMessages(.client), for: chat(clientMessages: []))
        expect(.noMessages(.server), for: chat(serverMessages: []))
    }

    @Test func `wire names must not be empty`() {
        expect(.emptyRawName(.client), for: chat(clientMessages: [ApiChannelMessage("", propertyName: "blank")]))
        expect(.emptyRawName(.server), for: chat(serverMessages: [ApiChannelMessage("", propertyName: "blank")]))
    }

    @Test func `wire names must be unique within a direction`() {
        expect(
            .duplicateRawName(.client, "say"),
            for: chat(clientMessages: [ApiChannelMessage("say"), ApiChannelMessage("say", draft.asRef, propertyName: "sayText")]),
        )
        expect(
            .duplicateRawName(.server, "message"),
            for: chat(serverMessages: [ApiChannelMessage("message"), ApiChannelMessage("message", propertyName: "other")]),
        )
    }

    @Test(arguments: [("member_typing", "memberTyping"), ("say", "Say"), ("member-left", "member_left")])
    func `mapped names must not collide once a target applies its naming`(first: String, second: String) {
        expect(.duplicatePropertyName(.server, second), for: chat(serverMessages: [ApiChannelMessage(first), ApiChannelMessage(second)]))
        expect(.duplicatePropertyName(.client, second), for: chat(clientMessages: [ApiChannelMessage(first), ApiChannelMessage(second)]))
    }

    @Test(arguments: [HttpMethod.post, .put, .patch, .delete])
    func `a message channel handshake must be a get`(method: HttpMethod) {
        expect(.notGetMethod(method), for: channelOperation(method: method))
    }

    @Test(arguments: [ApiRequestBody.json(nil), .binary(), .file, .multiPart(["file"])])
    func `a message channel cannot declare a request body`(request: ApiRequestBody) {
        expect(.requestBody, for: channelOperation(request: request))
    }

    @Test(arguments: [[200], [101, 200], []])
    func `a message channel accepts only 101`(statuses: [Int]) {
        expect(.notSwitchingProtocols(statuses), for: channelOperation(acceptableStatuses: statuses))
    }

    @Test func `a message channel rejects client only statuses`() {
        expect(.notSwitchingProtocols([101, 200]), for: chat().withClientOnlyAcceptableStatuses([200]))
    }

    @Test func `a message channel accepts header parameters`() throws {
        try package(chat(parameters: [.header("X-Client-Version", .string()).optional])).validateMessageChannels()
    }

    @Test func `a message channel rejects cookie parameters`() {
        expect(.cookieParameter("session"), for: chat(parameters: [.cookie("session", .string())]))
    }

    @Test(arguments: [ApiIdempotencyKeyRequirement.required, .optional])
    func `a message channel rejects an idempotency key`(requirement: ApiIdempotencyKeyRequirement) {
        expect(.idempotencyKey, for: chat().idempotent(requirement))
        expect(.idempotencyKey, for: chat(parameters: [.header("idempotency-key", .string())]))
    }

    @Test func `a message channel cannot declare handshake responses`() {
        expect(.handshakeResponse(status: 404), for: channelOperation(publicErrors: [.init(status: 404, response: .json(draft.asRef))]))
        expect(.handshakeResponse(status: 101), for: channelOperation(successResponses: [.init(status: 101, response: .none)]))
    }

    @Test func `a public error cannot be a message channel`() {
        let channel = ApiMessageChannel(clientMessages: [ApiChannelMessage("say")], serverMessages: [ApiChannelMessage("message")])
        let operation = ApiOperation.get(
            name: "lookup",
            path: .relative("/lookup"),
            response: draft.asRef,
            publicErrors: [.init(status: 409, response: .messageChannel(channel))],
        )

        expect(.notMainResponse(status: 409), for: operation)
    }

    @Test func `a success response override cannot be a message channel`() {
        let channel = ApiMessageChannel(clientMessages: [ApiChannelMessage("say")], serverMessages: [ApiChannelMessage("message")])
        let operation = ApiOperation.get(name: "lookup", path: .relative("/lookup"), response: draft.asRef, acceptableStatuses: [200, 202])
            .withSuccessResponse(status: 202, response: .messageChannel(channel))

        expect(.notMainResponse(status: 202), for: operation)
    }

    @Test func `message channels in referenced modules are validated`() {
        let package = ApiPackage(
            name: "Channels",
            targetDirUrl: URL(fileURLWithPath: "/unused"),
            modules: [],
            referencedModules: [ApiModule(name: "Shared", definitions: [ApiService(name: "Rooms", operations: [chat(serverMessages: [])])])],
        )

        #expect(throws: ApiMessageChannelError.invalid(operationName: "Chat", violation: .noMessages(.server))) {
            try package.validateMessageChannels()
        }
    }
}
