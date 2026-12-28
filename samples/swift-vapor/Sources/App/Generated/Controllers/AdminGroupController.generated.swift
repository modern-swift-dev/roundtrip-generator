// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public struct AdminGroupController: Sendable {
    private let service: any AdminGroupService
    private let security: any GeneratedSecurityMiddleware
    public init(service: any AdminGroupService, security: any GeneratedSecurityMiddleware) {
        self.service = service
        self.security = security
    }
    public func register(routes: RoutesBuilder) throws {
            routes.on(.POST, .constant("group"), body: .stream, use: create)
            routes.on(.PUT, .constant("group"), .parameter("group_id"), body: .stream, use: update)
            routes.on(.PATCH, .constant("group"), .parameter("group_id"), body: .stream, use: patch)
            routes.on(.DELETE, .constant("group"), .parameter("group_id"), use: delete)
            routes.on(.GET, .constant("group"), use: list)
            routes.on(.GET, .constant("group"), .parameter("group_id"), use: get)

    }
    private func create(req: Request) async throws -> Response {
            try await GeneratedBodyReader.collect(req, limit: req.application.generatedBodyLimits.json)
            let body = try GeneratedBodyReader.json(AdminGroupGroup.self, from: req)
            let serviceRequest = AdminGroupCreateOperationRequest(
                body: body
            )
            let serviceResponse = try await self.service.create(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200, 201])
    }
    private func update(req: Request) async throws -> Response {
            try await GeneratedBodyReader.collect(req, limit: req.application.generatedBodyLimits.json)
            try GeneratedRequestEncoding.validate(req.url.path)
            let groupId = try GeneratedRequestValueParser.required(req.parameters.get("group_id"), name: "group_id", as: Int64.self)
            let body = try GeneratedBodyReader.json(AdminGroupGroup.self, from: req)
            let serviceRequest = AdminGroupUpdateOperationRequest(
                groupId: groupId,
                body: body
            )
            let serviceResponse = try await self.service.update(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
    private func patch(req: Request) async throws -> Response {
            try await GeneratedBodyReader.collect(req, limit: req.application.generatedBodyLimits.json)
            try GeneratedRequestEncoding.validate(req.url.path)
            let groupId = try GeneratedRequestValueParser.required(req.parameters.get("group_id"), name: "group_id", as: Int64.self)
            let body = try GeneratedBodyReader.json(AdminGroupPatchedGroup.self, from: req)
            let serviceRequest = AdminGroupPatchOperationRequest(
                groupId: groupId,
                body: body
            )
            let serviceResponse = try await self.service.patch(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
    private func delete(req: Request) async throws -> Response {
            try GeneratedRequestEncoding.validate(req.url.path)
            let groupId = try GeneratedRequestValueParser.required(req.parameters.get("group_id"), name: "group_id", as: Int64.self)
            let serviceRequest = AdminGroupDeleteOperationRequest(
                groupId: groupId
            )
            let serviceResponse = try await self.service.delete(serviceRequest)
            return try GeneratedResponseEncoder.empty(serviceResponse, validStatusCodes: [200, 204, 205])
    }
    private func list(req: Request) async throws -> Response {
            let requestQuery = try GeneratedRequestQuery(request: req)
            let text = try GeneratedRequestValueParser.optionalString(requestQuery.value("text"))
            let serviceRequest = AdminGroupListOperationRequest(
                text: text
            )
            let serviceResponse = try await self.service.list(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
    private func get(req: Request) async throws -> Response {
            try GeneratedRequestEncoding.validate(req.url.path)
            let groupId = try GeneratedRequestValueParser.required(req.parameters.get("group_id"), name: "group_id", as: Int64.self)
            let serviceRequest = AdminGroupGetOperationRequest(
                groupId: groupId
            )
            let serviceResponse = try await self.service.get(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
}
