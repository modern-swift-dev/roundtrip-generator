// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public struct V1CatalogProductsProduct: Codable, Sendable {
    public var id: String
    public var name: String
    public var priceCents: Int
    public init(id: String, name: String, priceCents: Int) {
        self.id = id
        self.name = name
        self.priceCents = priceCents
    }
    public enum CodingKeys: String, CodingKey {
        case id
        case name
        case priceCents = "price_cents"
    }
}
