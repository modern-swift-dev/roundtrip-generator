// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public struct ShowcasePathsController: Sendable {
    private let service: any ShowcasePathsService
    private let security: any GeneratedSecurityMiddleware
    public init(service: any ShowcasePathsService, security: any GeneratedSecurityMiddleware) {
        self.service = service
        self.security = security
    }
    public func register(routes: RoutesBuilder) throws {
            routes.on(.GET, .constant("showcase"), .constant("paths"), .constant("caf%C3%A9%20au%20lait"), use: plain)
            routes.on(.GET, .constant("showcase"), .constant("paths"), .constant("caf%C3%A9%20noir"), use: encoded)
            routes.on(.GET, .constant("showcase"), .constant("paths"), .constant("-._~!$&\'()*+,;=:@"), use: punctuation)
            routes.on(.GET, .constant("showcase"), .constant("paths"), .constant("fn(x)+;"), use: punctuationEncoded)
            routes.on(.GET, .constant("showcase"), .constant("paths"), .constant("%2F%3F%23%25%5C"), use: reserved)
            routes.on(.GET, .constant("showcase"), .constant("paths"), .constant("%22%3C%3E%5B%5C%5D%5E%60%7C%7Bx%7D"), use: quoted)
            routes.on(.GET, .constant("showcase"), .constant("paths"), .constant("100%25"), use: percent)
            routes.on(.GET, .constant("showcase"), .constant("paths"), .constant("*"), .constant("**"), use: wildcards)
            routes.on(.GET, .constant("showcase"), .constant("paths"), .constant("items:batch"), use: batch)
            routes.on(.GET, .constant("showcase"), .constant("paths"), .constant("CASE"), use: upper)
            routes.on(.GET, .constant("showcase"), .constant("paths"), .constant("case"), use: lower)
            routes.on(.GET, .constant("showcase"), .constant("paths"), .constant("users"), .parameter("user-id"), use: hyphen)
            routes.on(.GET, .constant("showcase"), .constant("paths"), .constant("groups"), .parameter("group.id"), .constant("a%20b"), use: symbols)

    }
    private func plain(req: Request) async throws -> Response {
            let serviceRequest = ShowcasePathsPlainOperationRequest()
            let serviceResponse = try await self.service.plain(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
    private func encoded(req: Request) async throws -> Response {
            let serviceRequest = ShowcasePathsEncodedOperationRequest()
            let serviceResponse = try await self.service.encoded(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
    private func punctuation(req: Request) async throws -> Response {
            let serviceRequest = ShowcasePathsPunctuationOperationRequest()
            let serviceResponse = try await self.service.punctuation(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
    private func punctuationEncoded(req: Request) async throws -> Response {
            let serviceRequest = ShowcasePathsPunctuationEncodedOperationRequest()
            let serviceResponse = try await self.service.punctuationEncoded(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
    private func reserved(req: Request) async throws -> Response {
            let serviceRequest = ShowcasePathsReservedOperationRequest()
            let serviceResponse = try await self.service.reserved(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
    private func quoted(req: Request) async throws -> Response {
            let serviceRequest = ShowcasePathsQuotedOperationRequest()
            let serviceResponse = try await self.service.quoted(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
    private func percent(req: Request) async throws -> Response {
            let serviceRequest = ShowcasePathsPercentOperationRequest()
            let serviceResponse = try await self.service.percent(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
    private func wildcards(req: Request) async throws -> Response {
            let serviceRequest = ShowcasePathsWildcardsOperationRequest()
            let serviceResponse = try await self.service.wildcards(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
    private func batch(req: Request) async throws -> Response {
            let serviceRequest = ShowcasePathsBatchOperationRequest()
            let serviceResponse = try await self.service.batch(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
    private func upper(req: Request) async throws -> Response {
            let serviceRequest = ShowcasePathsUpperOperationRequest()
            let serviceResponse = try await self.service.upper(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
    private func lower(req: Request) async throws -> Response {
            let serviceRequest = ShowcasePathsLowerOperationRequest()
            let serviceResponse = try await self.service.lower(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
    private func hyphen(req: Request) async throws -> Response {
            try GeneratedRequestEncoding.validate(req.url.path)
            let userId = try GeneratedRequestValueParser.requiredString(req.parameters.get("user-id"), name: "user-id")
            let serviceRequest = ShowcasePathsHyphenOperationRequest(
                userId: userId
            )
            let serviceResponse = try await self.service.hyphen(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
    private func symbols(req: Request) async throws -> Response {
            try GeneratedRequestEncoding.validate(req.url.path)
            let groupId = try GeneratedRequestValueParser.requiredString(req.parameters.get("group.id"), name: "group.id")
            let serviceRequest = ShowcasePathsSymbolsOperationRequest(
                groupId: groupId
            )
            let serviceResponse = try await self.service.symbols(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
}
