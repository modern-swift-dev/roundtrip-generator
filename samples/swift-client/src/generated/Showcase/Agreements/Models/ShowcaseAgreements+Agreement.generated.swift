// ☠️☠️☠️ This is generated code, modify at your own risk
import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
public extension ShowcaseAgreementsApi {
    struct Agreement: Codable, Sendable {
        public var termsAccepted: Bool
        public var withdrawn: Bool?
        public var clause: AgreementClause?
        public var clauses: [AgreementClause]?
        public var signature: AgreementSignature?
        public init(termsAccepted: Bool = true, withdrawn: Bool? = false, clause: AgreementClause? = nil, clauses: [AgreementClause]? = nil, signature: AgreementSignature? = nil) {
            self.termsAccepted = termsAccepted
            self.withdrawn = withdrawn
            self.clause = clause
            self.clauses = clauses
            self.signature = signature
        }
        public enum CodingKeys: String, CodingKey {
            case termsAccepted = "terms_accepted"
            case withdrawn
            case clause
            case clauses
            case signature
        }
    }
}