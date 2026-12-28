// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public struct AdminConsentController: Sendable {
    private let service: any AdminConsentService
    private let security: any GeneratedSecurityMiddleware
    public init(service: any AdminConsentService, security: any GeneratedSecurityMiddleware) {
        self.service = service
        self.security = security
    }
    public func register(routes: RoutesBuilder) throws {
            routes.on(.POST, .constant("consent"), body: .stream, use: create)
            routes.on(.PATCH, .constant("consent"), .parameter("consent_id"), body: .stream, use: patch)
            routes.on(.GET, .constant("consent"), .parameter("consent_id"), use: get)

    }
    private func create(req: Request) async throws -> Response {
            try await GeneratedBodyReader.collect(req, limit: req.application.generatedBodyLimits.json)
            let body = try GeneratedBodyReader.json(AdminConsentConsent.self, from: req)
            let serviceRequest = AdminConsentCreateOperationRequest(
                body: body
            )
            let serviceResponse = try await self.service.create(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200, 201])
    }
    private func patch(req: Request) async throws -> Response {
            try await GeneratedBodyReader.collect(req, limit: req.application.generatedBodyLimits.json)
            try GeneratedRequestEncoding.validate(req.url.path)
            let consentId = try GeneratedRequestValueParser.requiredString(req.parameters.get("consent_id"), name: "consent_id")
            let body = try GeneratedBodyReader.json(AdminConsentPatchedConsent.self, from: req)
            let serviceRequest = AdminConsentPatchOperationRequest(
                consentId: consentId,
                body: body
            )
            let serviceResponse = try await self.service.patch(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
    private func get(req: Request) async throws -> Response {
            try GeneratedRequestEncoding.validate(req.url.path)
            let consentId = try GeneratedRequestValueParser.requiredString(req.parameters.get("consent_id"), name: "consent_id")
            let serviceRequest = AdminConsentGetOperationRequest(
                consentId: consentId
            )
            let serviceResponse = try await self.service.get(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
}
