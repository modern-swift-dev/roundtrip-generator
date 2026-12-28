// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public struct ShowcaseWebSocketsController: Sendable {
    private let service: any ShowcaseWebSocketsService
    private let security: any GeneratedSecurityMiddleware
    public init(service: any ShowcaseWebSocketsService, security: any GeneratedSecurityMiddleware) {
        self.service = service
        self.security = security
    }
    public func register(routes: RoutesBuilder) throws {
            routes.on(.GET, .constant("showcase"), .constant("rooms"), .parameter("room_id"), .constant("chat"), use: chat)

    }
    private func chat(req: Request) async throws -> Response {
            let messageChannel = try GeneratedMessageChannel<ShowcaseWebSocketsChatOperationClientMessage, ShowcaseWebSocketsChatOperationServerMessage>(request: req)
            let requestHeaders = try GeneratedRequestHeaders(request: req)
            let securityRequest = GeneratedSecurityRequest(request: req, headers: requestHeaders, operationID: "Showcase.WebSockets.Chat")
            try await self.security.requireAuthorization(securityRequest)
            try GeneratedRequestEncoding.validate(req.url.path)
            let requestQuery = try GeneratedRequestQuery(request: req)
            let roomId = try GeneratedRequestValueParser.requiredString(req.parameters.get("room_id"), name: "room_id")
            let nickname = try GeneratedRequestValueParser.optionalString(requestQuery.value("nickname"))
            let clientVersion = GeneratedRequestValueParser.optionalString(requestHeaders["X-Client-Version"])
            let apiKey = try GeneratedRequestValueParser.requiredString(requestHeaders["Authorization"], name: "Authorization")
            let serviceRequest = ShowcaseWebSocketsChatOperationRequest(
                roomId: roomId,
                nickname: nickname,
                clientVersion: clientVersion,
                apiKey: apiKey
            )
            let serviceResponse = try await self.service.chat(serviceRequest, messages: messageChannel.clientMessages)
            return messageChannel.upgrade(serverMessages: serviceResponse)
    }
}
