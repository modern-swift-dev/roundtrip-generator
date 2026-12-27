// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public protocol V2CatalogProductsService: Sendable {
    func listCategories(_ request: V2CatalogProductsListCategoriesOperationRequest) async throws -> GeneratedResponse<[ProductCategory]>
    func get(_ request: V2CatalogProductsGetOperationRequest) async throws -> GeneratedResponse<V2CatalogProductsProduct>
}

public struct NotImplementedV2CatalogProductsService: V2CatalogProductsService {
    public init() {
    }
    public func listCategories(_: V2CatalogProductsListCategoriesOperationRequest) async throws -> GeneratedResponse<[ProductCategory]> {
        throw Abort(.notImplemented)
    }
    public func get(_: V2CatalogProductsGetOperationRequest) async throws -> GeneratedResponse<V2CatalogProductsProduct> {
        throw Abort(.notImplemented)
    }
}
