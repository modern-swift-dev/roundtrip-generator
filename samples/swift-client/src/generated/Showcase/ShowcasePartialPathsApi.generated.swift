// ☠️☠️☠️ This is generated code, modify at your own risk
import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST

// sourcery: AutoMockable
public protocol ShowcasePartialPathsApiAsyncAwaitProtocol: Sendable {
    func item(
        request: ShowcasePartialPathsApi.ItemOperation.Request
    ) async throws -> ApiOperationResult<ShowcasePartialPathsApi.ItemOperation.Response>
    func itemCancel(
        request: ShowcasePartialPathsApi.ItemCancelOperation.Request
    ) async throws -> ApiOperationResult<ShowcasePartialPathsApi.ItemCancelOperation.Response>
    func file(
        request: ShowcasePartialPathsApi.FileOperation.Request
    ) async throws -> ApiOperationResult<ShowcasePartialPathsApi.FileOperation.Response>
    func price(
        request: ShowcasePartialPathsApi.PriceOperation.Request
    ) async throws -> ApiOperationResult<ShowcasePartialPathsApi.PriceOperation.Response>
    func range(
        request: ShowcasePartialPathsApi.RangeOperation.Request
    ) async throws -> ApiOperationResult<ShowcasePartialPathsApi.RangeOperation.Response>
}

public final class ShowcasePartialPathsApi: ShowcasePartialPathsApiAsyncAwaitProtocol, Sendable {
    private let client: any RestClientProtocol
    public init(client: any RestClientProtocol) {
        self.client = client
    }
    public func item(request: ItemOperation.Request) async throws -> ApiOperationResult<ItemOperation.Response> {
        return try await client.execute(
            request: request,
            validStatusCode: [200]
        )
    }
    public func itemCancel(request: ItemCancelOperation.Request) async throws -> ApiOperationResult<ItemCancelOperation.Response> {
        return try await client.execute(
            request: request,
            validStatusCode: [200]
        )
    }
    public func file(request: FileOperation.Request) async throws -> ApiOperationResult<FileOperation.Response> {
        return try await client.execute(
            request: request,
            validStatusCode: [200]
        )
    }
    public func price(request: PriceOperation.Request) async throws -> ApiOperationResult<PriceOperation.Response> {
        return try await client.execute(
            request: request,
            validStatusCode: [200]
        )
    }
    public func range(request: RangeOperation.Request) async throws -> ApiOperationResult<RangeOperation.Response> {
        return try await client.execute(
            request: request,
            validStatusCode: [200]
        )
    }
}