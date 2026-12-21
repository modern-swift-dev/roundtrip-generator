import Api
import ApiV1
#if canImport(Combine)
    import Combine
#endif
import Foundation
import RoundTrip
import RoundTripREST
import Testing
import Vapor

/// One app carries a client per API major and uses the newest major the server serves.
@Suite(.timeLimit(.minutes(1))) struct ApiMajorsClientTests {
    @Test func `v1 and v2 clients read their own product shape side by side`() async throws {
        try await withCatalogServer(servedMajors: [1, 2]) { client in
            let v1 = try await ApiV1.CatalogProductsApi(client: client).get(request: .init(productId: "p1")).value
            let v2 = try await Api.CatalogProductsApi(client: client).get(request: .init(productId: "p1")).value

            #expect(v1.name == "Lamp")
            #expect(v1.priceCents == 1999)
            #expect(v2.title == "Lamp")
            #expect(v2.price.amount == "19.99")
            #expect(v2.price.currency == "CAD")
        }
    }

    @Test func `an operation shared by both majors keeps its shape in each`() async throws {
        try await withCatalogServer(servedMajors: [1, 2]) { client in
            let v1 = try await ApiV1.CatalogProductsApi(client: client).listCategories(request: .init()).value
            let v2 = try await Api.CatalogProductsApi(client: client).listCategories(request: .init()).value

            #expect(v1.map(\.name) == ["Lighting"])
            #expect(v2.map(\.name) == ["Lighting"])
        }
    }

    @Test func `the app picks the newest major the server reports`() async throws {
        for (servedMajors, expectedName) in [([1], "Lamp (v1)"), ([1, 2], "Lamp (v2)")] {
            try await withCatalogServer(servedMajors: servedMajors) { client in
                let name = try await productName(client: client)
                #expect(name == expectedName)
            }
        }
    }

    /// Reads the unversioned meta endpoint, then uses the client of the newest major both sides support.
    private func productName(client: RestClient) async throws -> String {
        let meta = try await Api.MetaInfoApi(client: client).get(request: .init()).value
        if meta.majors.contains(2) {
            return try await "\(Api.CatalogProductsApi(client: client).get(request: .init(productId: "p1")).value.title) (v2)"
        }
        return try await "\(ApiV1.CatalogProductsApi(client: client).get(request: .init(productId: "p1")).value.name) (v1)"
    }
}

/// Runs `body` against a local server serving the catalog's majors `servedMajors` and the unversioned meta endpoint.
private func withCatalogServer(servedMajors: [Int], _ body: (RestClient) async throws -> Void) async throws {
    let app = try await Application.make(.testing)
    do {
        app.get("api", "meta") { _ in
            jsonResponse(#"{"majors":\#(servedMajors)}"#)
        }
        if servedMajors.contains(1) {
            app.get("api", "v1", "products", ":product_id") { _ in
                jsonResponse(#"{"id":"p1","name":"Lamp","price_cents":1999}"#)
            }
            app.get("api", "v1", "categories") { _ in
                jsonResponse(#"[{"id":"c1","name":"Lighting"}]"#)
            }
        }
        if servedMajors.contains(2) {
            app.get("api", "v2", "products", ":product_id") { _ in
                jsonResponse(#"{"id":"p1","title":"Lamp","price":{"amount":"19.99","currency":"CAD"}}"#)
            }
            app.get("api", "v2", "categories") { _ in
                jsonResponse(#"[{"id":"c1","name":"Lighting"}]"#)
            }
        }
        try await app.server.start(address: .hostname("127.0.0.1", port: 0))
        let port = try #require(app.http.server.shared.localAddress?.port)
        let baseURL = try #require(URL(string: "http://127.0.0.1:\(port)"))
        try await body(makeClient(baseURL: baseURL, apiKey: nil))
    } catch {
        await app.server.shutdown()
        try? await app.asyncShutdown()
        throw error
    }
    await app.server.shutdown()
    try await app.asyncShutdown()
}

private func jsonResponse(_ body: String) -> Response {
    Response(status: .ok, headers: ["Content-Type": "application/json"], body: .init(string: body))
}

private struct FixedBaseURL: BaseURLProvider {
    let baseURL: URL?
}

private struct FixedApiKey: ApiKeyProvider {
    let apiKey: String?
}

private func makeClient(baseURL: URL, apiKey: String?) -> RestClient {
    #if canImport(Combine)
        return RestClient(
            baseURLProvider: FixedBaseURL(baseURL: baseURL),
            apiKeyProvider: FixedApiKey(apiKey: apiKey),
            service: NetworkService(configuration: .ephemeral),
            headerProvider: nil,
            errorSubject: PassthroughSubject(),
        )
    #else
        return RestClient(
            baseURLProvider: FixedBaseURL(baseURL: baseURL),
            apiKeyProvider: FixedApiKey(apiKey: apiKey),
            service: NetworkService(configuration: .ephemeral),
            headerProvider: nil,
        )
    #endif
}
