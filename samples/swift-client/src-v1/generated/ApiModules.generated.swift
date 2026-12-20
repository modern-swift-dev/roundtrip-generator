import Combine
import Foundation
import RoundTrip
import RoundTripREST

/// ☠️☠️☠️ This is generated code, modify at your own risk
/// ⚠️⚠️⚠️ use of @unchecked Sendable is done here because PassthroughSubject is not
/// technically sendable, but is still completely thread-safe in the way it operates.
///
/// The collection of services
public struct ApiModules: @unchecked Sendable {
    /// The rest client
    public let restClient: any RestClientProtocol
    /// The subject that publishes all `ApiError`
    public let errorSubject: PassthroughSubject<ApiError, Never> = .init()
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
        restClient = RestClient(
            baseURLProvider: baseURLProvider,
            apiKeyProvider: apiKeyProvider,
            service: networkService,
            headerProvider: httpHeaderProvider,
            errorSubject: errorSubject
        )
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
        restClient = RestClient(
            baseURLProvider: baseURLProvider,
            apiKeyProvider: apiKeyProvider,
            service: networkService,
            headerProvider: httpHeaderProvider,
            errorSubject: errorSubject
        )
        self.metaModule = metaModule
        self.catalogModule = catalogModule
    }
}
