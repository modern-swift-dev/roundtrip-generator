// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public struct TenantProjectTaskController: Sendable {
    private let service: any TenantProjectTaskService
    private let security: any GeneratedSecurityMiddleware
    public init(service: any TenantProjectTaskService, security: any GeneratedSecurityMiddleware) {
        self.service = service
        self.security = security
    }
    public func register(routes: RoutesBuilder) throws {
            routes.on(.POST, .constant("project"), .parameter("project_id"), .constant("task"), body: .stream, use: create)
            routes.on(.PATCH, .constant("project"), .parameter("project_id"), .constant("task"), .parameter("task_id"), body: .stream, use: patch)
            routes.on(.GET, .constant("project"), .parameter("project_id"), .constant("task"), use: list)
            routes.on(.GET, .constant("project"), .parameter("project_id"), .constant("task"), .parameter("task_id"), use: get)
            routes.on(.PATCH, .constant("project"), .parameter("project_id"), .constant("task"), .parameter("task_id"), .constant("complete"), body: .stream, use: complete)

    }
    private func create(req: Request) async throws -> Response {
            try await GeneratedBodyReader.collect(req, limit: req.application.generatedBodyLimits.json)
            let requestHeaders = try GeneratedRequestHeaders(request: req)
            try GeneratedRequestEncoding.validate(req.url.path)
            let tenantId = try GeneratedRequestValueParser.requiredString(requestHeaders["X-Tenant-Id"], name: "X-Tenant-Id")
            let projectId = try GeneratedRequestValueParser.requiredString(req.parameters.get("project_id"), name: "project_id")
            let body = try GeneratedBodyReader.json(TenantProjectTaskTask.self, from: req)
            let serviceRequest = TenantProjectTaskCreateOperationRequest(
                tenantId: tenantId,
                projectId: projectId,
                body: body
            )
            let serviceResponse = try await self.service.create(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200, 201])
    }
    private func patch(req: Request) async throws -> Response {
            try await GeneratedBodyReader.collect(req, limit: req.application.generatedBodyLimits.json)
            let requestHeaders = try GeneratedRequestHeaders(request: req)
            try GeneratedRequestEncoding.validate(req.url.path)
            let tenantId = try GeneratedRequestValueParser.requiredString(requestHeaders["X-Tenant-Id"], name: "X-Tenant-Id")
            let projectId = try GeneratedRequestValueParser.requiredString(req.parameters.get("project_id"), name: "project_id")
            let taskId = try GeneratedRequestValueParser.requiredString(req.parameters.get("task_id"), name: "task_id")
            let body = try GeneratedBodyReader.json(TenantProjectTaskPatchedTask.self, from: req)
            let serviceRequest = TenantProjectTaskPatchOperationRequest(
                tenantId: tenantId,
                projectId: projectId,
                taskId: taskId,
                body: body
            )
            let serviceResponse = try await self.service.patch(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
    private func list(req: Request) async throws -> Response {
            let requestHeaders = try GeneratedRequestHeaders(request: req)
            try GeneratedRequestEncoding.validate(req.url.path)
            let requestQuery = try GeneratedRequestQuery(request: req)
            let tenantId = try GeneratedRequestValueParser.requiredString(requestHeaders["X-Tenant-Id"], name: "X-Tenant-Id")
            let projectId = try GeneratedRequestValueParser.requiredString(req.parameters.get("project_id"), name: "project_id")
            let done = try GeneratedRequestValueParser.optional(requestQuery.value("done"), name: "done", as: Bool.self)
            let serviceRequest = TenantProjectTaskListOperationRequest(
                tenantId: tenantId,
                projectId: projectId,
                done: done
            )
            let serviceResponse = try await self.service.list(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
    private func get(req: Request) async throws -> Response {
            let requestHeaders = try GeneratedRequestHeaders(request: req)
            try GeneratedRequestEncoding.validate(req.url.path)
            let tenantId = try GeneratedRequestValueParser.requiredString(requestHeaders["X-Tenant-Id"], name: "X-Tenant-Id")
            let projectId = try GeneratedRequestValueParser.requiredString(req.parameters.get("project_id"), name: "project_id")
            let taskId = try GeneratedRequestValueParser.requiredString(req.parameters.get("task_id"), name: "task_id")
            let serviceRequest = TenantProjectTaskGetOperationRequest(
                tenantId: tenantId,
                projectId: projectId,
                taskId: taskId
            )
            let serviceResponse = try await self.service.get(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
    private func complete(req: Request) async throws -> Response {
            try await GeneratedBodyReader.collect(req, limit: req.application.generatedBodyLimits.json)
            let requestHeaders = try GeneratedRequestHeaders(request: req)
            let securityRequest = GeneratedSecurityRequest(request: req, headers: requestHeaders, operationID: "Tenant.ProjectTask.Complete")
            try await self.security.authorizeOptional(securityRequest)
            try GeneratedRequestEncoding.validate(req.url.path)
            let requestQuery = try GeneratedRequestQuery(request: req)
            let tenantId = try GeneratedRequestValueParser.requiredString(requestHeaders["X-Tenant-Id"], name: "X-Tenant-Id")
            let projectId = try GeneratedRequestValueParser.requiredString(req.parameters.get("project_id"), name: "project_id")
            let taskId = try GeneratedRequestValueParser.requiredString(req.parameters.get("task_id"), name: "task_id")
            let notify = (try GeneratedRequestValueParser.optional(requestQuery.value("notify"), name: "notify", as: Bool.self)) ?? true
            let apiKey = GeneratedRequestValueParser.optionalString(requestHeaders["Authorization"])
            let body = try GeneratedBodyReader.json(TenantProjectTaskCompleteTaskRequest.self, from: req)
            let serviceRequest = TenantProjectTaskCompleteOperationRequest(
                tenantId: tenantId,
                projectId: projectId,
                taskId: taskId,
                notify: notify,
                apiKey: apiKey,
                body: body
            )
            let serviceResponse = try await self.service.complete(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
}
