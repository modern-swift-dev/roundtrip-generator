import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST

// ☠️☠️☠️ This is generated code, modify at your own risk
// sourcery: AutoMockable
public protocol CatalogProductsApiAsyncAwaitProtocol: Sendable {
    func listCategories(
        request: CatalogProductsApi.ListCategoriesOperation.Request
    ) async throws -> ApiOperationResult<CatalogProductsApi.ListCategoriesOperation.Response>
    func get(
        request: CatalogProductsApi.GetOperation.Request
    ) async throws -> ApiOperationResult<CatalogProductsApi.GetOperation.Response>
}

// ☠️☠️☠️ This is generated code, modify at your own risk
public final class CatalogProductsApi: CatalogProductsApiAsyncAwaitProtocol, Sendable {
    private let client: any RestClientProtocol
    public init(client: any RestClientProtocol) {
        self.client = client
    }
    public func listCategories(request: ListCategoriesOperation.Request) async throws -> ApiOperationResult<ListCategoriesOperation.Response> {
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