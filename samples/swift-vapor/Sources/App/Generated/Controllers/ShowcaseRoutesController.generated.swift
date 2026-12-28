// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public struct ShowcaseRoutesController: Sendable {
    private let service: any ShowcaseRoutesService
    private let security: any GeneratedSecurityMiddleware
    public init(service: any ShowcaseRoutesService, security: any GeneratedSecurityMiddleware) {
        self.service = service
        self.security = security
    }
    public func register(routes: RoutesBuilder) throws {
            routes.on(.GET, .constant("showcase"), .constant("routes"), .constant("users"), .parameter("id"), use: getUser)
            routes.on(.DELETE, .constant("showcase"), .constant("routes"), .constant("users"), .parameter("user_id"), use: deleteUser)
            routes.on(.GET, .constant("showcase"), .constant("routes"), .constant("users"), .parameter("id"), .constant("posts"), use: listPosts)
            routes.on(.GET, .constant("showcase"), .constant("routes"), .constant("users"), .parameter("id"), .constant("posts"), .parameter("id_2"), use: getPost)

    }
    private func getUser(req: Request) async throws -> Response {
            try GeneratedRequestEncoding.validate(req.url.path)
            let id = try GeneratedRequestValueParser.requiredString(req.parameters.get("id"), name: "id")
            let serviceRequest = ShowcaseRoutesGetUserOperationRequest(
                id: id
            )
            let serviceResponse = try await self.service.getUser(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
    private func deleteUser(req: Request) async throws -> Response {
            try GeneratedRequestEncoding.validate(req.url.path)
            let userId = try GeneratedRequestValueParser.requiredString(req.parameters.get("user_id"), name: "user_id")
            let serviceRequest = ShowcaseRoutesDeleteUserOperationRequest(
                userId: userId
            )
            let serviceResponse = try await self.service.deleteUser(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
    private func listPosts(req: Request) async throws -> Response {
            try GeneratedRequestEncoding.validate(req.url.path)
            let userId = try GeneratedRequestValueParser.requiredString(req.parameters.get("id"), name: "user_id")
            let serviceRequest = ShowcaseRoutesListPostsOperationRequest(
                userId: userId
            )
            let serviceResponse = try await self.service.listPosts(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
    private func getPost(req: Request) async throws -> Response {
            try GeneratedRequestEncoding.validate(req.url.path)
            let owner = try GeneratedRequestValueParser.requiredString(req.parameters.get("id"), name: "owner")
            let id = try GeneratedRequestValueParser.requiredString(req.parameters.get("id_2"), name: "id")
            let serviceRequest = ShowcaseRoutesGetPostOperationRequest(
                owner: owner,
                id: id
            )
            let serviceResponse = try await self.service.getPost(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
}
