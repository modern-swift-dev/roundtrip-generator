// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public struct V2CatalogProductsProduct: Codable, Sendable {
    public var id: String
    public var title: String
    public var price: V2CatalogProductsProductMoney
    public init(id: String, title: String, price: V2CatalogProductsProductMoney) {
        self.id = id
        self.title = title
        self.price = price
    }
}
