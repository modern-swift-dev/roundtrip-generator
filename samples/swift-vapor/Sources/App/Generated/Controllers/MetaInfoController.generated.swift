// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public struct MetaInfoController: Sendable {
    private let service: any MetaInfoService
    private let security: any GeneratedSecurityMiddleware
    public init(service: any MetaInfoService, security: any GeneratedSecurityMiddleware) {
        self.service = service
        self.security = security
    }
    public func register(routes: RoutesBuilder) throws {
            routes.on(.GET, .constant("api"), .constant("meta"), use: get)

    }
    private func get(req: Request) async throws -> Response {
            let serviceRequest = MetaInfoGetOperationRequest()
            let serviceResponse = try await self.service.get(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
}
