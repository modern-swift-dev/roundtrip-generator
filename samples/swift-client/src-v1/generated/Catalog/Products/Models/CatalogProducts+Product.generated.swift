import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
// ☠️☠️☠️ This is generated code, modify at your own risk
public extension CatalogProductsApi {
    struct Product: Codable, Sendable {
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
}