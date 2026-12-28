// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public struct AdminUserController: Sendable {
    private let service: any AdminUserService
    private let security: any GeneratedSecurityMiddleware
    public init(service: any AdminUserService, security: any GeneratedSecurityMiddleware) {
        self.service = service
        self.security = security
    }
    public func register(routes: RoutesBuilder) throws {
            routes.on(.POST, .constant("user"), body: .stream, use: create)
            routes.on(.PUT, .constant("user"), .parameter("user_id"), body: .stream, use: update)
            routes.on(.PATCH, .constant("user"), .parameter("user_id"), body: .stream, use: patch)
            routes.on(.DELETE, .constant("user"), .parameter("user_id"), use: delete)
            routes.on(.GET, .constant("user"), use: list)
            routes.on(.GET, .constant("user"), .parameter("user_id"), use: get)

    }
    private func create(req: Request) async throws -> Response {
            try await GeneratedBodyReader.collect(req, limit: req.application.generatedBodyLimits.json)
            let body = try GeneratedBodyReader.json(AdminUserUser.self, from: req)
            let serviceRequest = AdminUserCreateOperationRequest(
                body: body
            )
            let serviceResponse = try await self.service.create(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200, 201])
    }
    private func update(req: Request) async throws -> Response {
            try await GeneratedBodyReader.collect(req, limit: req.application.generatedBodyLimits.json)
            try GeneratedRequestEncoding.validate(req.url.path)
            let userId = try GeneratedRequestValueParser.required(req.parameters.get("user_id"), name: "user_id", as: Int64.self)
            let body = try GeneratedBodyReader.json(AdminUserUser.self, from: req)
            let serviceRequest = AdminUserUpdateOperationRequest(
                userId: userId,
                body: body
            )
            let serviceResponse = try await self.service.update(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
    private func patch(req: Request) async throws -> Response {
            try await GeneratedBodyReader.collect(req, limit: req.application.generatedBodyLimits.json)
            try GeneratedRequestEncoding.validate(req.url.path)
            let userId = try GeneratedRequestValueParser.required(req.parameters.get("user_id"), name: "user_id", as: Int64.self)
            let body = try GeneratedBodyReader.json(AdminUserPatchedUser.self, from: req)
            let serviceRequest = AdminUserPatchOperationRequest(
                userId: userId,
                body: body
            )
            let serviceResponse = try await self.service.patch(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
    private func delete(req: Request) async throws -> Response {
            try GeneratedRequestEncoding.validate(req.url.path)
            let userId = try GeneratedRequestValueParser.required(req.parameters.get("user_id"), name: "user_id", as: Int64.self)
            let serviceRequest = AdminUserDeleteOperationRequest(
                userId: userId
            )
            let serviceResponse = try await self.service.delete(serviceRequest)
            return try GeneratedResponseEncoder.empty(serviceResponse, validStatusCodes: [200, 204, 205])
    }
    private func list(req: Request) async throws -> Response {
            let requestQuery = try GeneratedRequestQuery(request: req)
            let text = try GeneratedRequestValueParser.optionalString(requestQuery.value("text"))
            let serviceRequest = AdminUserListOperationRequest(
                text: text
            )
            let serviceResponse = try await self.service.list(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
    private func get(req: Request) async throws -> Response {
            try GeneratedRequestEncoding.validate(req.url.path)
            let userId = try GeneratedRequestValueParser.required(req.parameters.get("user_id"), name: "user_id", as: Int64.self)
            let serviceRequest = AdminUserGetOperationRequest(
                userId: userId
            )
            let serviceResponse = try await self.service.get(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
}
