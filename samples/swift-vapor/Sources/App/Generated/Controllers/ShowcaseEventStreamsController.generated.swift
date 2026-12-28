// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public struct ShowcaseEventStreamsController: Sendable {
    private let service: any ShowcaseEventStreamsService
    private let security: any GeneratedSecurityMiddleware
    public init(service: any ShowcaseEventStreamsService, security: any GeneratedSecurityMiddleware) {
        self.service = service
        self.security = security
    }
    public func register(routes: RoutesBuilder) throws {
            routes.on(.GET, .constant("showcase"), .constant("events"), .constant("notifications"), use: watchNotifications)
            routes.on(.POST, .constant("showcase"), .constant("events"), .constant("reports"), body: .stream, use: generateReport)

    }
    private func watchNotifications(req: Request) async throws -> Response {
            let requestHeaders = try GeneratedRequestHeaders(request: req)
            let requestQuery = try GeneratedRequestQuery(request: req)
            let channel = try GeneratedRequestValueParser.optionalString(requestQuery.value("channel"))
            let lastEventId = GeneratedRequestValueParser.optionalString(requestHeaders["Last-Event-ID"])
            let serviceRequest = ShowcaseEventStreamsWatchNotificationsOperationRequest(
                channel: channel,
                lastEventId: lastEventId
            )
            let serviceResponse = try await self.service.watchNotifications(serviceRequest)
            return try GeneratedResponseEncoder.eventStream(serviceResponse, request: req, validStatusCodes: [200])
    }
    private func generateReport(req: Request) async throws -> Response {
            try await GeneratedBodyReader.collect(req, limit: req.application.generatedBodyLimits.json)
            let requestHeaders = try GeneratedRequestHeaders(request: req)
            let securityRequest = GeneratedSecurityRequest(request: req, headers: requestHeaders, operationID: "Showcase.EventStreams.GenerateReport")
            try await self.security.requireAuthorization(securityRequest)
            let apiKey = try GeneratedRequestValueParser.requiredString(requestHeaders["Authorization"], name: "Authorization")
            let body = try GeneratedBodyReader.json(ShowcaseEventStreamsReportRequest.self, from: req)
            let serviceRequest = ShowcaseEventStreamsGenerateReportOperationRequest(
                apiKey: apiKey,
                body: body
            )
            let serviceResponse = try await self.service.generateReport(serviceRequest)
            return try GeneratedResponseEncoder.eventStream(serviceResponse, request: req, validStatusCodes: [200])
    }
}
