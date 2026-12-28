import App
import Foundation
import Testing
import Vapor

/// One application serves the catalog's v1 and v2 side by side, each with its own `Product`.
@Suite(.timeLimit(.minutes(1))) struct ApiMajorHTTPTests {
    @Test func `each major answers with its own product`() async throws {
        func register(on app: Application) throws {
            try V1CatalogProductsController(service: CatalogV1(), security: AllowAllGeneratedSecurityMiddleware()).register(routes: app)
            try V2CatalogProductsController(service: CatalogV2(), security: AllowAllGeneratedSecurityMiddleware()).register(routes: app)
        }
        try await TestServer.run(register) { server in
            for (path, expected) in [
                ("/api/v1/products/p1", #"{"id":"p1","name":"Lamp","price_cents":1999}"#),
                ("/api/v2/products/p1", #"{"id":"p1","title":"Lamp","price":{"amount":"19.99","currency":"CAD"}}"#),
                ("/api/v1/categories", #"[{"id":"c1","name":"Lighting"}]"#),
                ("/api/v2/categories", #"[{"id":"c1","name":"Lighting"}]"#)
            ] {
                let response = try await server.response(.GET, path)
                #expect(response.status == .ok)
                #expect(try json(response.body) == json(expected))
            }
        }
    }

    private func json(_ text: String) throws -> NSObject? {
        try JSONSerialization.jsonObject(with: Data(text.utf8)) as? NSObject
    }
}

private let categories = [ProductCategory(id: "c1", name: "Lighting")]

private struct CatalogV1: V1CatalogProductsService {
    func listCategories(_: V1CatalogProductsListCategoriesOperationRequest) async throws -> GeneratedResponse<[ProductCategory]> {
        GeneratedResponse(value: categories)
    }

    func get(_ request: V1CatalogProductsGetOperationRequest) async throws -> GeneratedResponse<V1CatalogProductsProduct> {
        GeneratedResponse(value: V1CatalogProductsProduct(id: request.productId, name: "Lamp", priceCents: 1999))
    }
}

private struct CatalogV2: V2CatalogProductsService {
    func listCategories(_: V2CatalogProductsListCategoriesOperationRequest) async throws -> GeneratedResponse<[ProductCategory]> {
        GeneratedResponse(value: categories)
    }

    func get(_ request: V2CatalogProductsGetOperationRequest) async throws -> GeneratedResponse<V2CatalogProductsProduct> {
        GeneratedResponse(value: V2CatalogProductsProduct(id: request.productId, title: "Lamp", price: V2CatalogProductsProductMoney(amount: "19.99", currency: "CAD")))
    }
}
