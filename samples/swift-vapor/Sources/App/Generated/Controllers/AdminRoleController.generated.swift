// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public struct AdminRoleController: Sendable {
    private let service: any AdminRoleService
    private let security: any GeneratedSecurityMiddleware
    public init(service: any AdminRoleService, security: any GeneratedSecurityMiddleware) {
        self.service = service
        self.security = security
    }
    public func register(routes: RoutesBuilder) throws {
            routes.on(.POST, .constant("role"), body: .stream, use: create)
            routes.on(.PUT, .constant("role"), .parameter("role_id"), body: .stream, use: update)
            routes.on(.PATCH, .constant("role"), .parameter("role_id"), body: .stream, use: patch)
            routes.on(.DELETE, .constant("role"), .parameter("role_id"), use: delete)
            routes.on(.GET, .constant("role"), use: list)
            routes.on(.GET, .constant("role"), .parameter("role_id"), use: get)

    }
    private func create(req: Request) async throws -> Response {
            try await GeneratedBodyReader.collect(req, limit: req.application.generatedBodyLimits.json)
            let body = try GeneratedBodyReader.json(AdminRoleRole.self, from: req)
            let serviceRequest = AdminRoleCreateOperationRequest(
                body: body
            )
            let serviceResponse = try await self.service.create(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200, 201])
    }
    private func update(req: Request) async throws -> Response {
            try await GeneratedBodyReader.collect(req, limit: req.application.generatedBodyLimits.json)
            try GeneratedRequestEncoding.validate(req.url.path)
            let roleId = try GeneratedRequestValueParser.required(req.parameters.get("role_id"), name: "role_id", as: Int64.self)
            let body = try GeneratedBodyReader.json(AdminRoleRole.self, from: req)
            let serviceRequest = AdminRoleUpdateOperationRequest(
                roleId: roleId,
                body: body
            )
            let serviceResponse = try await self.service.update(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
    private func patch(req: Request) async throws -> Response {
            try await GeneratedBodyReader.collect(req, limit: req.application.generatedBodyLimits.json)
            try GeneratedRequestEncoding.validate(req.url.path)
            let roleId = try GeneratedRequestValueParser.required(req.parameters.get("role_id"), name: "role_id", as: Int64.self)
            let body = try GeneratedBodyReader.json(AdminRolePatchedRole.self, from: req)
            let serviceRequest = AdminRolePatchOperationRequest(
                roleId: roleId,
                body: body
            )
            let serviceResponse = try await self.service.patch(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
    private func delete(req: Request) async throws -> Response {
            try GeneratedRequestEncoding.validate(req.url.path)
            let roleId = try GeneratedRequestValueParser.required(req.parameters.get("role_id"), name: "role_id", as: Int64.self)
            let serviceRequest = AdminRoleDeleteOperationRequest(
                roleId: roleId
            )
            let serviceResponse = try await self.service.delete(serviceRequest)
            return try GeneratedResponseEncoder.empty(serviceResponse, validStatusCodes: [200, 204, 205])
    }
    private func list(req: Request) async throws -> Response {
            let requestQuery = try GeneratedRequestQuery(request: req)
            let text = try GeneratedRequestValueParser.optionalString(requestQuery.value("text"))
            let serviceRequest = AdminRoleListOperationRequest(
                text: text
            )
            let serviceResponse = try await self.service.list(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
    private func get(req: Request) async throws -> Response {
            try GeneratedRequestEncoding.validate(req.url.path)
            let roleId = try GeneratedRequestValueParser.required(req.parameters.get("role_id"), name: "role_id", as: Int64.self)
            let serviceRequest = AdminRoleGetOperationRequest(
                roleId: roleId
            )
            let serviceResponse = try await self.service.get(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
}
