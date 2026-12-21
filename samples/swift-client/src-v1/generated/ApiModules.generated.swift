#if canImport(Combine)
    import Combine
#endif
import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
// ☠️☠️☠️ This is generated code, modify at your own risk
/// ⚠️⚠️⚠️ use of @unchecked Sendable is done here because PassthroughSubject is not
/// technically sendable, but is still completely thread-safe in the way it operates.
///
/// The collection of services
public struct ApiModules: @unchecked Sendable {
    /// The rest client
    public let restClient: any RestClientProtocol
    #if canImport(Combine)
        /// The subject that publishes all `ApiError`
        public let errorSubject: PassthroughSubject<ApiError, Never> = .init()
    #endif
    /// MetaApiModule
    public let metaModule: MetaApiModule
    /// CatalogApiModule
    public let catalogModule: CatalogApiModule
    /// initializer
    public init(
        apiKeyProvider: any ApiKeyProvider,
        baseURLProvider: any BaseURLProvider,
        networkService: any NetworkServiceProtocol,
        httpHeaderProvider: any DefaultHttpHeaderProvider
    ) {
        #if canImport(Combine)
            restClient = RestClient(
                baseURLProvider: baseURLProvider,
                apiKeyProvider: apiKeyProvider,
                service: networkService,
                headerProvider: httpHeaderProvider,
                errorSubject: errorSubject
            )
        #else
            restClient = RestClient(
                baseURLProvider: baseURLProvider,
                apiKeyProvider: apiKeyProvider,
                service: networkService,
                headerProvider: httpHeaderProvider
            )
        #endif
        metaModule = MetaApiModule(client: restClient)
        catalogModule = CatalogApiModule(client: restClient)
    }
    /// initializer
    public init(
        apiKeyProvider: any ApiKeyProvider,
        baseURLProvider: any BaseURLProvider,
        networkService: any NetworkServiceProtocol,
        httpHeaderProvider: any DefaultHttpHeaderProvider,
        metaModule: MetaApiModule,
        catalogModule: CatalogApiModule
    ) {
        #if canImport(Combine)
            restClient = RestClient(
                baseURLProvider: baseURLProvider,
                apiKeyProvider: apiKeyProvider,
                service: networkService,
                headerProvider: httpHeaderProvider,
                errorSubject: errorSubject
            )
        #else
            restClient = RestClient(
                baseURLProvider: baseURLProvider,
                apiKeyProvider: apiKeyProvider,
                service: networkService,
                headerProvider: httpHeaderProvider
            )
        #endif
        self.metaModule = metaModule
        self.catalogModule = catalogModule
    }
}