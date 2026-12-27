// Generated code. Do not edit.
import Foundation
import Vapor

public struct ShowcaseParametersController: Sendable {
    private let service: any ShowcaseParametersService
    private let security: any GeneratedSecurityMiddleware
    public init(service: any ShowcaseParametersService, security: any GeneratedSecurityMiddleware) {
        self.service = service
        self.security = security
    }
    public func register(routes: RoutesBuilder) throws {
            routes.on(.GET, .constant("showcase"), .constant("parameters"), .constant("dates"), .parameter("path_day"), .parameter("path_instant"), use: echoDates)

    }
    private func echoDates(req: Request) async throws -> Response {
            let requestHeaders = try GeneratedRequestHeaders(request: req)
            let pathDay = try GeneratedRequestValueParser.requiredDateOnly(req.parameters.get("path_day"), name: "path_day")
            let pathInstant = try GeneratedRequestValueParser.requiredDate(req.parameters.get("path_instant"), name: "path_instant")
            let queryDay = try GeneratedRequestValueParser.requiredDateOnly(req.query[String.self, at: "query_day"], name: "query_day")
            let queryInstant = try GeneratedRequestValueParser.optionalDate(req.query[String.self, at: "query_instant"], name: "query_instant")
            let headerDay = try GeneratedRequestValueParser.optionalDateOnly(requestHeaders["X-Day"], name: "X-Day")
            let headerInstant = try GeneratedRequestValueParser.requiredDate(requestHeaders["X-Instant"], name: "X-Instant")
            let cookieDay = try GeneratedRequestValueParser.requiredDateOnly(requestHeaders.cookies["cookie_day"], name: "cookie_day")
            let cookieInstant = try GeneratedRequestValueParser.optionalDate(requestHeaders.cookies["cookie_instant"], name: "cookie_instant")
            let serviceRequest = ShowcaseParametersEchoDatesOperationRequest(
                pathDay: pathDay,
                pathInstant: pathInstant,
                queryDay: queryDay,
                queryInstant: queryInstant,
                headerDay: headerDay,
                headerInstant: headerInstant,
                cookieDay: cookieDay,
                cookieInstant: cookieInstant
            )
            let serviceResponse = try await service.echoDates(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
}
