// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public protocol ShowcaseRoutesService: Sendable {
    func getUser(_ request: ShowcaseRoutesGetUserOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho>
    func deleteUser(_ request: ShowcaseRoutesDeleteUserOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho>
    func listPosts(_ request: ShowcaseRoutesListPostsOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho>
    func getPost(_ request: ShowcaseRoutesGetPostOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho>
    func getMe(_ request: ShowcaseRoutesGetMeOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho>
    func getMyTeamSection(_ request: ShowcaseRoutesGetMyTeamSectionOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho>
    func getTeamEntry(_ request: ShowcaseRoutesGetTeamEntryOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho>
}

public struct NotImplementedShowcaseRoutesService: ShowcaseRoutesService {
    public init() {
    }
    public func getUser(_: ShowcaseRoutesGetUserOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho> {
        throw Abort(.notImplemented)
    }
    public func deleteUser(_: ShowcaseRoutesDeleteUserOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho> {
        throw Abort(.notImplemented)
    }
    public func listPosts(_: ShowcaseRoutesListPostsOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho> {
        throw Abort(.notImplemented)
    }
    public func getPost(_: ShowcaseRoutesGetPostOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho> {
        throw Abort(.notImplemented)
    }
    public func getMe(_: ShowcaseRoutesGetMeOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho> {
        throw Abort(.notImplemented)
    }
    public func getMyTeamSection(_: ShowcaseRoutesGetMyTeamSectionOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho> {
        throw Abort(.notImplemented)
    }
    public func getTeamEntry(_: ShowcaseRoutesGetTeamEntryOperationRequest) async throws -> GeneratedResponse<ShowcaseRoutesRouteEcho> {
        throw Abort(.notImplemented)
    }
}
