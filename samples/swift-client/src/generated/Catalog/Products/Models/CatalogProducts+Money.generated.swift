import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
// ☠️☠️☠️ This is generated code, modify at your own risk
public extension CatalogProductsApi {
    struct Money: Codable, Sendable {
        public var amount: String
        public var currency: String
        public init(amount: String, currency: String) {
            self.amount = amount
            self.currency = currency
        }
        public enum CodingKeys: String, CodingKey {
            case amount
            case currency
        }
    }
}