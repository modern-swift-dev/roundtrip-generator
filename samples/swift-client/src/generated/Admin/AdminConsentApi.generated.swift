// ☠️☠️☠️ This is generated code, modify at your own risk
import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST

// sourcery: AutoMockable
public protocol AdminConsentApiAsyncAwaitProtocol: Sendable {
    func create(
        request: AdminConsentApi.CreateOperation.Request
    ) async throws -> ApiOperationResult<AdminConsentApi.CreateOperation.Response>
    func patch(
        request: AdminConsentApi.PatchOperation.Request
    ) async throws -> ApiOperationResult<AdminConsentApi.PatchOperation.Response>
    func get(
        request: AdminConsentApi.GetOperation.Request
    ) async throws -> ApiOperationResult<AdminConsentApi.GetOperation.Response>
}

public final class AdminConsentApi: AdminConsentApiAsyncAwaitProtocol, Sendable {
    private let client: any RestClientProtocol
    public init(client: any RestClientProtocol) {
        self.client = client
    }
    public func create(request: CreateOperation.Request) async throws -> ApiOperationResult<CreateOperation.Response> {
        return try await client.execute(
            request: request,
            validStatusCode: [200, 201]
        )
    }
    public func patch(request: PatchOperation.Request) async throws -> ApiOperationResult<PatchOperation.Response> {
        return try await client.execute(
            request: request,
            validStatusCode: [200]
        )
    }
    public func get(request: GetOperation.Request) async throws -> ApiOperationResult<GetOperation.Response> {
        return try await client.execute(
            request: request,
            validStatusCode: [200]
        )
    }
}