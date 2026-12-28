// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public struct V1CatalogProductsController: Sendable {
    private let service: any V1CatalogProductsService
    private let security: any GeneratedSecurityMiddleware
    public init(service: any V1CatalogProductsService, security: any GeneratedSecurityMiddleware) {
        self.service = service
        self.security = security
    }
    public func register(routes: RoutesBuilder) throws {
            routes.on(.GET, .constant("api"), .constant("v1"), .constant("categories"), use: listCategories)
            routes.on(.GET, .constant("api"), .constant("v1"), .constant("products"), .parameter("product_id"), use: get)

    }
    private func listCategories(req: Request) async throws -> Response {
            let serviceRequest = V1CatalogProductsListCategoriesOperationRequest()
            let serviceResponse = try await self.service.listCategories(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
    private func get(req: Request) async throws -> Response {
            try GeneratedRequestEncoding.validate(req.url.path)
            let productId = try GeneratedRequestValueParser.requiredString(req.parameters.get("product_id"), name: "product_id")
            let serviceRequest = V1CatalogProductsGetOperationRequest(
                productId: productId
            )
            let serviceResponse = try await self.service.get(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
}
