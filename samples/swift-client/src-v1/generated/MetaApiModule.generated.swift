import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
// ☠️☠️☠️ This is generated code, modify at your own risk
public struct MetaApiModule: Sendable {
    /// MetaInfoApiAsyncAwaitProtocol
    public let infoAsyncApi: any MetaInfoApiAsyncAwaitProtocol
    /// Initializer
    public init(client: any RestClientProtocol) {
        let infoImpl = MetaInfoApi(client: client)
        infoAsyncApi = infoImpl
    }
    /// Initializer
    public init(
        infoAsyncApi: any MetaInfoApiAsyncAwaitProtocol
    ) {
        self.infoAsyncApi = infoAsyncApi
    }
}