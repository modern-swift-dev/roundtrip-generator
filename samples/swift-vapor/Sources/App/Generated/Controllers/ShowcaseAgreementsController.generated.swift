// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public struct ShowcaseAgreementsController: Sendable {
    private let service: any ShowcaseAgreementsService
    private let security: any GeneratedSecurityMiddleware
    public init(service: any ShowcaseAgreementsService, security: any GeneratedSecurityMiddleware) {
        self.service = service
        self.security = security
    }
    public func register(routes: RoutesBuilder) throws {
            routes.on(.POST, .constant("showcase"), .constant("agreements"), body: .stream, use: createAgreement)
            routes.on(.PUT, .constant("showcase"), .constant("agreements"), body: .stream, use: replaceAgreements)

    }
    private func createAgreement(req: Request) async throws -> Response {
            try await GeneratedBodyReader.collect(req, limit: req.application.generatedBodyLimits.json)
            let body = try GeneratedBodyReader.json(ShowcaseAgreementsAgreement.self, from: req)
            let serviceRequest = ShowcaseAgreementsCreateAgreementOperationRequest(
                body: body
            )
            let serviceResponse = try await self.service.createAgreement(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
    private func replaceAgreements(req: Request) async throws -> Response {
            try await GeneratedBodyReader.collect(req, limit: req.application.generatedBodyLimits.json)
            let body = try GeneratedBodyReader.json([ShowcaseAgreementsAgreement].self, from: req)
            let serviceRequest = ShowcaseAgreementsReplaceAgreementsOperationRequest(
                body: body
            )
            let serviceResponse = try await self.service.replaceAgreements(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
}
