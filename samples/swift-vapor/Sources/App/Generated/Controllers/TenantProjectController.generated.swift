// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public struct TenantProjectController: Sendable {
    private let service: any TenantProjectService
    private let security: any GeneratedSecurityMiddleware
    public init(service: any TenantProjectService, security: any GeneratedSecurityMiddleware) {
        self.service = service
        self.security = security
    }
    public func register(routes: RoutesBuilder) throws {
            routes.on(.POST, .constant("project"), body: .stream, use: create)
            routes.on(.PUT, .constant("project"), .parameter("project_id"), body: .stream, use: update)
            routes.on(.DELETE, .constant("project"), .parameter("project_id"), use: delete)
            routes.on(.GET, .constant("project"), use: list)
            routes.on(.GET, .constant("project"), .parameter("project_id"), use: get)
            routes.on(.POST, .constant("project"), .parameter("project_id"), .constant("archive"), use: archive)

    }
    private func create(req: Request) async throws -> Response {
            try await GeneratedBodyReader.collect(req, limit: req.application.generatedBodyLimits.json)
            let requestHeaders = try GeneratedRequestHeaders(request: req)
            let tenantId = try GeneratedRequestValueParser.requiredString(requestHeaders["X-Tenant-Id"], name: "X-Tenant-Id")
            let body = try GeneratedBodyReader.json(TenantProjectProject.self, from: req)
            let serviceRequest = TenantProjectCreateOperationRequest(
                tenantId: tenantId,
                body: body
            )
            let serviceResponse = try await self.service.create(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200, 201])
    }
    private func update(req: Request) async throws -> Response {
            try await GeneratedBodyReader.collect(req, limit: req.application.generatedBodyLimits.json)
            let requestHeaders = try GeneratedRequestHeaders(request: req)
            try GeneratedRequestEncoding.validate(req.url.path)
            let tenantId = try GeneratedRequestValueParser.requiredString(requestHeaders["X-Tenant-Id"], name: "X-Tenant-Id")
            let projectId = try GeneratedRequestValueParser.requiredString(req.parameters.get("project_id"), name: "project_id")
            let body = try GeneratedBodyReader.json(TenantProjectProject.self, from: req)
            let serviceRequest = TenantProjectUpdateOperationRequest(
                tenantId: tenantId,
                projectId: projectId,
                body: body
            )
            let serviceResponse = try await self.service.update(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
    private func delete(req: Request) async throws -> Response {
            let requestHeaders = try GeneratedRequestHeaders(request: req)
            try GeneratedRequestEncoding.validate(req.url.path)
            let tenantId = try GeneratedRequestValueParser.requiredString(requestHeaders["X-Tenant-Id"], name: "X-Tenant-Id")
            let projectId = try GeneratedRequestValueParser.requiredString(req.parameters.get("project_id"), name: "project_id")
            let serviceRequest = TenantProjectDeleteOperationRequest(
                tenantId: tenantId,
                projectId: projectId
            )
            let serviceResponse = try await self.service.delete(serviceRequest)
            return try GeneratedResponseEncoder.empty(serviceResponse, validStatusCodes: [200, 204, 205])
    }
    private func list(req: Request) async throws -> Response {
            let requestHeaders = try GeneratedRequestHeaders(request: req)
            let requestQuery = try GeneratedRequestQuery(request: req)
            let tenantId = try GeneratedRequestValueParser.requiredString(requestHeaders["X-Tenant-Id"], name: "X-Tenant-Id")
            let status = (try GeneratedRequestValueParser.optionalStringRawEnumArray(requestQuery.value("status"), name: "status", as: TenantStatus.self)) ?? [.active]
            let includeArchived = (try GeneratedRequestValueParser.optional(requestQuery.value("include_archived"), name: "include_archived", as: Bool.self)) ?? false
            let serviceRequest = TenantProjectListOperationRequest(
                tenantId: tenantId,
                status: status,
                includeArchived: includeArchived
            )
            let serviceResponse = try await self.service.list(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
    private func get(req: Request) async throws -> Response {
            let requestHeaders = try GeneratedRequestHeaders(request: req)
            try GeneratedRequestEncoding.validate(req.url.path)
            let tenantId = try GeneratedRequestValueParser.requiredString(requestHeaders["X-Tenant-Id"], name: "X-Tenant-Id")
            let projectId = try GeneratedRequestValueParser.requiredString(req.parameters.get("project_id"), name: "project_id")
            let serviceRequest = TenantProjectGetOperationRequest(
                tenantId: tenantId,
                projectId: projectId
            )
            let serviceResponse = try await self.service.get(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
    private func archive(req: Request) async throws -> Response {
            let requestHeaders = try GeneratedRequestHeaders(request: req)
            let securityRequest = GeneratedSecurityRequest(request: req, headers: requestHeaders, operationID: "Tenant.Project.Archive")
            try await self.security.requireAuthorization(securityRequest)
            try GeneratedRequestEncoding.validate(req.url.path)
            let requestQuery = try GeneratedRequestQuery(request: req)
            let tenantId = try GeneratedRequestValueParser.requiredString(requestHeaders["X-Tenant-Id"], name: "X-Tenant-Id")
            let projectId = try GeneratedRequestValueParser.requiredString(req.parameters.get("project_id"), name: "project_id")
            let cascade = (try GeneratedRequestValueParser.optional(requestQuery.value("cascade"), name: "cascade", as: Bool.self)) ?? false
            let idempotencyKey = try GeneratedRequestValueParser.requiredString(requestHeaders["Idempotency-Key"], name: "Idempotency-Key")
            let apiKey = try GeneratedRequestValueParser.requiredString(requestHeaders["Authorization"], name: "Authorization")
            let serviceRequest = TenantProjectArchiveOperationRequest(
                tenantId: tenantId,
                projectId: projectId,
                cascade: cascade,
                idempotencyKey: idempotencyKey,
                apiKey: apiKey
            )
            let serviceResponse = try await self.service.archive(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200, 202])
    }
}
