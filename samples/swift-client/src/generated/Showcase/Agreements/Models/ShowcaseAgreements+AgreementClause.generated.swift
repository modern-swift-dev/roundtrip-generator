// ☠️☠️☠️ This is generated code, modify at your own risk
import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
public extension ShowcaseAgreementsApi {
    struct AgreementClause: Codable, Sendable {
        public var accepted: Bool
        public init(accepted: Bool = true) {
            self.accepted = accepted
        }
        public enum CodingKeys: String, CodingKey {
            case accepted
        }
    }
}