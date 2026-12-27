// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Vapor

public func configure(
    _ app: Application,
    services: GeneratedApiServices = .notImplemented,
    security: (any GeneratedSecurityMiddleware)? = nil
) async throws {
    guard let security else {
        throw MissingSecurityMiddlewareError()
    }
    try routes(app, services: services, security: security)
}

public struct MissingSecurityMiddlewareError: Error, CustomStringConvertible {
    public var description: String {
        "The API has secured operations: pass a GeneratedSecurityMiddleware to configure(_:services:security:)."
    }
}
