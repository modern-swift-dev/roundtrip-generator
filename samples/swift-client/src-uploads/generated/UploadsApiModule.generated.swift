// ☠️☠️☠️ This is generated code, modify at your own risk
import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
public struct UploadsApiModule: Sendable {
    /// UploadsBodiesApiAsyncAwaitProtocol
    public let bodiesAsyncApi: any UploadsBodiesApiAsyncAwaitProtocol
    /// Initializer
    public init(client: any RestClientProtocol) {
        let bodiesImpl = UploadsBodiesApi(client: client)
        bodiesAsyncApi = bodiesImpl
    }
    /// Initializer
    public init(
        bodiesAsyncApi: any UploadsBodiesApiAsyncAwaitProtocol
    ) {
        self.bodiesAsyncApi = bodiesAsyncApi
    }
}