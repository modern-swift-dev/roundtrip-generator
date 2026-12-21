import Api
import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import Testing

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
}
