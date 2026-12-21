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
        public var title: String
        public var price: Money
        public init(id: String, title: String, price: Money) {
            self.id = id
            self.title = title
            self.price = price
        }
        public enum CodingKeys: String, CodingKey {
            case id
            case title
            case price
        }
    }
}