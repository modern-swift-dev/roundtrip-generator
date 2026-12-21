import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
// ☠️☠️☠️ This is generated code, modify at your own risk
public struct CatalogApiModule: Sendable {
    /// CatalogProductsApiAsyncAwaitProtocol
    public let productsAsyncApi: any CatalogProductsApiAsyncAwaitProtocol
    /// Initializer
    public init(client: any RestClientProtocol) {
        let productsImpl = CatalogProductsApi(client: client)
        productsAsyncApi = productsImpl
    }
    /// Initializer
    public init(
        productsAsyncApi: any CatalogProductsApiAsyncAwaitProtocol
    ) {
        self.productsAsyncApi = productsAsyncApi
    }
}