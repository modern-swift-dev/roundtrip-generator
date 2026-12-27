import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
// ☠️☠️☠️ This is generated code, modify at your own risk
public struct ShowcaseApiModule: Sendable {
    /// ShowcaseSampleModelsApiAsyncAwaitProtocol
    public let sampleModelsAsyncApi: any ShowcaseSampleModelsApiAsyncAwaitProtocol
    /// ShowcaseTransportApiAsyncAwaitProtocol
    public let transportAsyncApi: any ShowcaseTransportApiAsyncAwaitProtocol
    /// ShowcaseEventStreamsApiAsyncAwaitProtocol
    public let eventStreamsAsyncApi: any ShowcaseEventStreamsApiAsyncAwaitProtocol
    /// ShowcaseWebSocketsApiAsyncAwaitProtocol
    public let webSocketsAsyncApi: any ShowcaseWebSocketsApiAsyncAwaitProtocol
    /// ShowcaseParametersApiAsyncAwaitProtocol
    public let parametersAsyncApi: any ShowcaseParametersApiAsyncAwaitProtocol
    /// Initializer
    public init(client: any RestClientProtocol) {
        let sampleModelsImpl = ShowcaseSampleModelsApi(client: client)
        sampleModelsAsyncApi = sampleModelsImpl
        let transportImpl = ShowcaseTransportApi(client: client)
        transportAsyncApi = transportImpl
        let eventStreamsImpl = ShowcaseEventStreamsApi(client: client)
        eventStreamsAsyncApi = eventStreamsImpl
        let webSocketsImpl = ShowcaseWebSocketsApi(client: client)
        webSocketsAsyncApi = webSocketsImpl
        let parametersImpl = ShowcaseParametersApi(client: client)
        parametersAsyncApi = parametersImpl
    }
    /// Initializer
    public init(
        sampleModelsAsyncApi: any ShowcaseSampleModelsApiAsyncAwaitProtocol,
        transportAsyncApi: any ShowcaseTransportApiAsyncAwaitProtocol,
        eventStreamsAsyncApi: any ShowcaseEventStreamsApiAsyncAwaitProtocol,
        webSocketsAsyncApi: any ShowcaseWebSocketsApiAsyncAwaitProtocol,
        parametersAsyncApi: any ShowcaseParametersApiAsyncAwaitProtocol
    ) {
        self.sampleModelsAsyncApi = sampleModelsAsyncApi
        self.transportAsyncApi = transportAsyncApi
        self.eventStreamsAsyncApi = eventStreamsAsyncApi
        self.webSocketsAsyncApi = webSocketsAsyncApi
        self.parametersAsyncApi = parametersAsyncApi
    }
}