import Api
import Foundation
import RoundTrip
import Testing
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif

/// Operations append their path to the path of the base URL, with and without path parameters.
struct RequestURLTests {
    @Test(arguments: [
        ("https://example.com", "https://example.com"),
        ("https://example.com/", "https://example.com"),
        ("https://example.com/gateway", "https://example.com/gateway"),
        ("https://example.com/gateway/", "https://example.com/gateway"),
        ("https://example.com/my%2Fgateway", "https://example.com/my%2Fgateway")
    ])
    func `path is appended to the path of the base URL`(baseURL: String, expectedPrefix: String) throws {
        let baseURL = try #require(URL(string: baseURL))

        let categories = try CatalogProductsApi.ListCategoriesOperation.Request().buildRequest(baseUrl: baseURL, encoder: JSONEncoder())
        let product = try CatalogProductsApi.GetOperation.Request(productId: "a/b c").buildRequest(baseUrl: baseURL, encoder: JSONEncoder())

        #expect(categories.url?.absoluteString == "\(expectedPrefix)/api/v2/categories")
        #expect(product.url?.absoluteString == "\(expectedPrefix)/api/v2/products/a%2Fb%20c")
    }

    /// `URLSession` sends dot segments as they are, and servers and proxies resolve them to another endpoint.
    @Test(arguments: ["", ".", ".."])
    func `path value that changes the endpoint is refused`(value: String) throws {
        let baseURL = try #require(URL(string: "https://example.com"))

        let refusal = #expect(throws: ApiError.self) {
            try CatalogProductsApi.GetOperation.Request(productId: value).buildRequest(baseUrl: baseURL, encoder: JSONEncoder())
        }
        guard case .invalidURL = refusal else {
            Issue.record("Expected an invalid URL, got \(String(describing: refusal))")
            return
        }
    }

    @Test(arguments: [("...", "..."), (".a", ".a"), ("%2e%2e", "%252e%252e"), ("../x", "..%2Fx")])
    func `path value that only looks like a dot segment is sent`(value: String, segment: String) throws {
        let baseURL = try #require(URL(string: "https://example.com"))

        let request = try CatalogProductsApi.GetOperation.Request(productId: value).buildRequest(baseUrl: baseURL, encoder: JSONEncoder())

        #expect(request.url?.absoluteString == "https://example.com/api/v2/products/\(segment)")
    }
}
