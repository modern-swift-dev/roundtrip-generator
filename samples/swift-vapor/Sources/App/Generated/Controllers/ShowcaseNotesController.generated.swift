// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public struct ShowcaseNotesController: Sendable {
    private let service: any ShowcaseNotesService
    private let security: any GeneratedSecurityMiddleware
    public init(service: any ShowcaseNotesService, security: any GeneratedSecurityMiddleware) {
        self.service = service
        self.security = security
    }
    public func register(routes: RoutesBuilder) throws {
            routes.on(.POST, .constant("showcase"), .constant("notes"), body: .stream, use: echoNotes)

    }
    private func echoNotes(req: Request) async throws -> Response {
            try await GeneratedBodyReader.collect(req, limit: req.application.generatedBodyLimits.json)
            let body = try GeneratedBodyReader.json(ShowcaseNotesNotePair.self, from: req)
            let serviceRequest = ShowcaseNotesEchoNotesOperationRequest(
                body: body
            )
            let serviceResponse = try await self.service.echoNotes(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
}
