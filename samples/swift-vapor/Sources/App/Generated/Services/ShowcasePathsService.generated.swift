// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public protocol ShowcasePathsService: Sendable {
    func plain(_ request: ShowcasePathsPlainOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho>
    func encoded(_ request: ShowcasePathsEncodedOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho>
    func punctuation(_ request: ShowcasePathsPunctuationOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho>
    func punctuationEncoded(_ request: ShowcasePathsPunctuationEncodedOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho>
    func reserved(_ request: ShowcasePathsReservedOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho>
    func quoted(_ request: ShowcasePathsQuotedOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho>
    func percent(_ request: ShowcasePathsPercentOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho>
    func wildcards(_ request: ShowcasePathsWildcardsOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho>
    func batch(_ request: ShowcasePathsBatchOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho>
    func upper(_ request: ShowcasePathsUpperOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho>
    func lower(_ request: ShowcasePathsLowerOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho>
    func hyphen(_ request: ShowcasePathsHyphenOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho>
    func symbols(_ request: ShowcasePathsSymbolsOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho>
}

public struct NotImplementedShowcasePathsService: ShowcasePathsService {
    public init() {
    }
    public func plain(_: ShowcasePathsPlainOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho> {
        throw Abort(.notImplemented)
    }
    public func encoded(_: ShowcasePathsEncodedOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho> {
        throw Abort(.notImplemented)
    }
    public func punctuation(_: ShowcasePathsPunctuationOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho> {
        throw Abort(.notImplemented)
    }
    public func punctuationEncoded(_: ShowcasePathsPunctuationEncodedOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho> {
        throw Abort(.notImplemented)
    }
    public func reserved(_: ShowcasePathsReservedOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho> {
        throw Abort(.notImplemented)
    }
    public func quoted(_: ShowcasePathsQuotedOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho> {
        throw Abort(.notImplemented)
    }
    public func percent(_: ShowcasePathsPercentOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho> {
        throw Abort(.notImplemented)
    }
    public func wildcards(_: ShowcasePathsWildcardsOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho> {
        throw Abort(.notImplemented)
    }
    public func batch(_: ShowcasePathsBatchOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho> {
        throw Abort(.notImplemented)
    }
    public func upper(_: ShowcasePathsUpperOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho> {
        throw Abort(.notImplemented)
    }
    public func lower(_: ShowcasePathsLowerOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho> {
        throw Abort(.notImplemented)
    }
    public func hyphen(_: ShowcasePathsHyphenOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho> {
        throw Abort(.notImplemented)
    }
    public func symbols(_: ShowcasePathsSymbolsOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho> {
        throw Abort(.notImplemented)
    }
}
