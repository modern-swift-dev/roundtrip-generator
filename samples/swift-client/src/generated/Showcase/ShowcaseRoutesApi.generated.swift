// ☠️☠️☠️ This is generated code, modify at your own risk
import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST

// sourcery: AutoMockable
public protocol ShowcaseRoutesApiAsyncAwaitProtocol: Sendable {
    func getUser(
        request: ShowcaseRoutesApi.GetUserOperation.Request
    ) async throws -> ApiOperationResult<ShowcaseRoutesApi.GetUserOperation.Response>
    func deleteUser(
        request: ShowcaseRoutesApi.DeleteUserOperation.Request
    ) async throws -> ApiOperationResult<ShowcaseRoutesApi.DeleteUserOperation.Response>
    func listPosts(
        request: ShowcaseRoutesApi.ListPostsOperation.Request
    ) async throws -> ApiOperationResult<ShowcaseRoutesApi.ListPostsOperation.Response>
    func getPost(
        request: ShowcaseRoutesApi.GetPostOperation.Request
    ) async throws -> ApiOperationResult<ShowcaseRoutesApi.GetPostOperation.Response>
    func getMe(
        request: ShowcaseRoutesApi.GetMeOperation.Request
    ) async throws -> ApiOperationResult<ShowcaseRoutesApi.GetMeOperation.Response>
    func getMyTeamSection(
        request: ShowcaseRoutesApi.GetMyTeamSectionOperation.Request
    ) async throws -> ApiOperationResult<ShowcaseRoutesApi.GetMyTeamSectionOperation.Response>
    func getTeamEntry(
        request: ShowcaseRoutesApi.GetTeamEntryOperation.Request
    ) async throws -> ApiOperationResult<ShowcaseRoutesApi.GetTeamEntryOperation.Response>
}

public final class ShowcaseRoutesApi: ShowcaseRoutesApiAsyncAwaitProtocol, Sendable {
    private let client: any RestClientProtocol
    public init(client: any RestClientProtocol) {
        self.client = client
    }
    public func getUser(request: GetUserOperation.Request) async throws -> ApiOperationResult<GetUserOperation.Response> {
        return try await client.execute(
            request: request,
            validStatusCode: [200]
        )
    }
    public func deleteUser(request: DeleteUserOperation.Request) async throws -> ApiOperationResult<DeleteUserOperation.Response> {
        return try await client.execute(
            request: request,
            validStatusCode: [200]
        )
    }
    public func listPosts(request: ListPostsOperation.Request) async throws -> ApiOperationResult<ListPostsOperation.Response> {
        return try await client.execute(
            request: request,
            validStatusCode: [200]
        )
    }
    public func getPost(request: GetPostOperation.Request) async throws -> ApiOperationResult<GetPostOperation.Response> {
        return try await client.execute(
            request: request,
            validStatusCode: [200]
        )
    }
    public func getMe(request: GetMeOperation.Request) async throws -> ApiOperationResult<GetMeOperation.Response> {
        return try await client.execute(
            request: request,
            validStatusCode: [200]
        )
    }
    public func getMyTeamSection(request: GetMyTeamSectionOperation.Request) async throws -> ApiOperationResult<GetMyTeamSectionOperation.Response> {
        return try await client.execute(
            request: request,
            validStatusCode: [200]
        )
    }
    public func getTeamEntry(request: GetTeamEntryOperation.Request) async throws -> ApiOperationResult<GetTeamEntryOperation.Response> {
        return try await client.execute(
            request: request,
            validStatusCode: [200]
        )
    }
}