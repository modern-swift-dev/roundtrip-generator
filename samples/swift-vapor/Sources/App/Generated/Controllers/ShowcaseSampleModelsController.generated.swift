// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public struct ShowcaseSampleModelsController: Sendable {
    private let service: any ShowcaseSampleModelsService
    private let security: any GeneratedSecurityMiddleware
    public init(service: any ShowcaseSampleModelsService, security: any GeneratedSecurityMiddleware) {
        self.service = service
        self.security = security
    }
    public func register(routes: RoutesBuilder) throws {
            routes.on(.GET, .constant("showcase"), .constant("matrix"), .parameter("matrix_id"), use: getMatrix)
            routes.on(.POST, .constant("showcase"), .constant("notifications"), body: .stream, use: createNotification)
            // Skipped followRuntimeUrl: runtime paths cannot be registered by a backend.
    }
    private func getMatrix(req: Request) async throws -> Response {
            let requestHeaders = try GeneratedRequestHeaders(request: req)
            let securityRequest = GeneratedSecurityRequest(request: req, headers: requestHeaders, operationID: "Showcase.SampleModels.GetMatrix")
            try await self.security.authorizeOptional(securityRequest)
            try GeneratedRequestEncoding.validate(req.url.path)
            let requestQuery = try GeneratedRequestQuery(request: req)
            let matrixId = try GeneratedRequestValueParser.requiredString(req.parameters.get("matrix_id"), name: "matrix_id")
            let visible = (try GeneratedRequestValueParser.optional(requestQuery.value("visible"), name: "visible", as: Bool.self)) ?? true
            let visibility = (try GeneratedRequestValueParser.optionalStringRawEnum(requestQuery.value("visibility"), name: "visibility", as: ShowcaseSampleVisibility.self)) ?? .`public`
            let scores = (try GeneratedRequestValueParser.optionalIntRawEnumArray(requestQuery.value("scores"), name: "scores", as: ShowcaseSampleModelsPrimitiveMatrixSampleScore.self)) ?? [.high]
            let traceId = GeneratedRequestValueParser.optionalString(requestHeaders["X-Trace-Id"])
            let sampleSession = GeneratedRequestValueParser.optionalString(requestHeaders.cookies["sample_session"])
            let apiKey = GeneratedRequestValueParser.optionalString(requestHeaders["Authorization"])
            let serviceRequest = ShowcaseSampleModelsGetMatrixOperationRequest(
                matrixId: matrixId,
                visible: visible,
                visibility: visibility,
                scores: scores,
                traceId: traceId,
                sampleSession: sampleSession,
                apiKey: apiKey
            )
            let serviceResponse = try await self.service.getMatrix(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
    private func createNotification(req: Request) async throws -> Response {
            try await GeneratedBodyReader.collect(req, limit: req.application.generatedBodyLimits.json)
            let requestHeaders = try GeneratedRequestHeaders(request: req)
            let securityRequest = GeneratedSecurityRequest(request: req, headers: requestHeaders, operationID: "Showcase.SampleModels.CreateNotification")
            try await self.security.requireAuthorization(securityRequest)
            let idempotencyKey = GeneratedRequestValueParser.optionalString(requestHeaders["Idempotency-Key"])
            let apiKey = try GeneratedRequestValueParser.requiredString(requestHeaders["Authorization"], name: "Authorization")
            let body = try GeneratedBodyReader.json(ShowcaseNotificationEnvelope.self, from: req)
            let serviceRequest = ShowcaseSampleModelsCreateNotificationOperationRequest(
                idempotencyKey: idempotencyKey,
                apiKey: apiKey,
                body: body
            )
            let serviceResponse = try await self.service.createNotification(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200, 201, 202])
    }
}
