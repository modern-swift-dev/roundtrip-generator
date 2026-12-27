// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public protocol V1CatalogProductsService: Sendable {
    func listCategories(_ request: V1CatalogProductsListCategoriesOperationRequest) async throws -> GeneratedResponse<[ProductCategory]>
    func get(_ request: V1CatalogProductsGetOperationRequest) async throws -> GeneratedResponse<V1CatalogProductsProduct>
}

public struct NotImplementedV1CatalogProductsService: V1CatalogProductsService {
    public init() {
    }
    public func listCategories(_: V1CatalogProductsListCategoriesOperationRequest) async throws -> GeneratedResponse<[ProductCategory]> {
        throw Abort(.notImplemented)
    }
    public func get(_: V1CatalogProductsGetOperationRequest) async throws -> GeneratedResponse<V1CatalogProductsProduct> {
        throw Abort(.notImplemented)
    }
}
