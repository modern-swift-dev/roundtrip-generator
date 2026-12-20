// Swift that uses the sample's iOS framework as an app would. CI type-checks it with warnings as errors, so the
// framework's Swift API stays usable: Swift cannot implement Kotlin suspend functions or omit default arguments.
import Api
import Foundation

actor TokenStore {
    private var token: String?

    func set(_ token: String?) {
        self.token = token
    }

    func current() -> String? {
        token
    }
}

/// A client whose API key comes from the app's token store on every request.
func makeClient(tokens: TokenStore) -> KtorRestClient {
    KtorRestClient(
        baseUrlProvider: StaticBaseUrlProvider(baseUrl: "https://api.example.com"),
        apiKeyProvider: BlockApiKeyProvider { completion in
            Task {
                completion.complete(apiKey: await tokens.current())
            }
        },
        defaultHttpHeaderProvider: StaticDefaultHttpHeaderProvider(headers: ["X-Client": "ios"]),
    )
}

/// A client with a fixed API key and headers computed per request.
func makeClient(apiKey: String) -> KtorRestClient {
    KtorRestClient(
        baseUrlProvider: BlockBaseUrlProvider { completion in
            completion.complete(baseUrl: "https://api.example.com")
        },
        apiKeyProvider: StaticApiKeyProvider(apiKey: apiKey),
        defaultHttpHeaderProvider: BlockDefaultHttpHeaderProvider { completion in
            completion.complete(headers: ["X-Request-Id": UUID().uuidString])
        },
    )
}

/// Both majors' services on one client, under their stable Swift names.
func services(client: KtorRestClient) -> (CatalogProductsApi, V1CatalogProductsApi, ApiModules) {
    (CatalogProductsApiService(client: client), V1CatalogProductsApiService(client: client), ApiModules(client: client))
}
