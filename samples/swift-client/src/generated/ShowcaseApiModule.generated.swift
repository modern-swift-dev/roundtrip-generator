// ☠️☠️☠️ This is generated code, modify at your own risk
import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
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
    /// ShowcaseRoutesApiAsyncAwaitProtocol
    public let routesAsyncApi: any ShowcaseRoutesApiAsyncAwaitProtocol
    /// ShowcasePathsApiAsyncAwaitProtocol
    public let pathsAsyncApi: any ShowcasePathsApiAsyncAwaitProtocol
    /// ShowcasePartialPathsApiAsyncAwaitProtocol
    public let partialPathsAsyncApi: any ShowcasePartialPathsApiAsyncAwaitProtocol
    /// ShowcaseNotesApiAsyncAwaitProtocol
    public let notesAsyncApi: any ShowcaseNotesApiAsyncAwaitProtocol
    /// ShowcaseAgreementsApiAsyncAwaitProtocol
    public let agreementsAsyncApi: any ShowcaseAgreementsApiAsyncAwaitProtocol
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
        let routesImpl = ShowcaseRoutesApi(client: client)
        routesAsyncApi = routesImpl
        let pathsImpl = ShowcasePathsApi(client: client)
        pathsAsyncApi = pathsImpl
        let partialPathsImpl = ShowcasePartialPathsApi(client: client)
        partialPathsAsyncApi = partialPathsImpl
        let notesImpl = ShowcaseNotesApi(client: client)
        notesAsyncApi = notesImpl
        let agreementsImpl = ShowcaseAgreementsApi(client: client)
        agreementsAsyncApi = agreementsImpl
    }
    /// Initializer
    public init(
        sampleModelsAsyncApi: any ShowcaseSampleModelsApiAsyncAwaitProtocol,
        transportAsyncApi: any ShowcaseTransportApiAsyncAwaitProtocol,
        eventStreamsAsyncApi: any ShowcaseEventStreamsApiAsyncAwaitProtocol,
        webSocketsAsyncApi: any ShowcaseWebSocketsApiAsyncAwaitProtocol,
        parametersAsyncApi: any ShowcaseParametersApiAsyncAwaitProtocol,
        routesAsyncApi: any ShowcaseRoutesApiAsyncAwaitProtocol,
        pathsAsyncApi: any ShowcasePathsApiAsyncAwaitProtocol,
        partialPathsAsyncApi: any ShowcasePartialPathsApiAsyncAwaitProtocol,
        notesAsyncApi: any ShowcaseNotesApiAsyncAwaitProtocol,
        agreementsAsyncApi: any ShowcaseAgreementsApiAsyncAwaitProtocol
    ) {
        self.sampleModelsAsyncApi = sampleModelsAsyncApi
        self.transportAsyncApi = transportAsyncApi
        self.eventStreamsAsyncApi = eventStreamsAsyncApi
        self.webSocketsAsyncApi = webSocketsAsyncApi
        self.parametersAsyncApi = parametersAsyncApi
        self.routesAsyncApi = routesAsyncApi
        self.pathsAsyncApi = pathsAsyncApi
        self.partialPathsAsyncApi = partialPathsAsyncApi
        self.notesAsyncApi = notesAsyncApi
        self.agreementsAsyncApi = agreementsAsyncApi
    }
}