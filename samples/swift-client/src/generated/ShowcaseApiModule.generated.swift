import Combine
import Foundation
import RoundTrip
import RoundTripREST

/// ☠️☠️☠️ This is generated code, modify at your own risk
public struct ShowcaseApiModule: Sendable {
    /// ShowcaseSampleModelsApiAsyncAwaitProtocol
    public let sampleModelsAsyncApi: any ShowcaseSampleModelsApiAsyncAwaitProtocol
    /// ShowcaseTransportApiAsyncAwaitProtocol
    public let transportAsyncApi: any ShowcaseTransportApiAsyncAwaitProtocol
    /// ShowcaseEventStreamsApiAsyncAwaitProtocol
    public let eventStreamsAsyncApi: any ShowcaseEventStreamsApiAsyncAwaitProtocol
    /// Initializer
    public init(client: any RestClientProtocol) {
        let sampleModelsImpl = ShowcaseSampleModelsApi(client: client)
        sampleModelsAsyncApi = sampleModelsImpl
        let transportImpl = ShowcaseTransportApi(client: client)
        transportAsyncApi = transportImpl
        let eventStreamsImpl = ShowcaseEventStreamsApi(client: client)
        eventStreamsAsyncApi = eventStreamsImpl
    }

    /// Initializer
    public init(
        sampleModelsAsyncApi: any ShowcaseSampleModelsApiAsyncAwaitProtocol,
        transportAsyncApi: any ShowcaseTransportApiAsyncAwaitProtocol,
        eventStreamsAsyncApi: any ShowcaseEventStreamsApiAsyncAwaitProtocol
    ) {
        self.sampleModelsAsyncApi = sampleModelsAsyncApi
        self.transportAsyncApi = transportAsyncApi
        self.eventStreamsAsyncApi = eventStreamsAsyncApi
    }
}
