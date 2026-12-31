// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public struct ShowcaseAgreementsAgreement: Codable, Sendable {
    public var termsAccepted: Bool
    public var withdrawn: Bool?
    public var clause: ShowcaseAgreementsAgreementClause?
    public var clauses: [ShowcaseAgreementsAgreementClause]?
    public var signature: ShowcaseAgreementsAgreementSignature?
    public init(termsAccepted: Bool = true, withdrawn: Bool? = nil, clause: ShowcaseAgreementsAgreementClause? = nil, clauses: [ShowcaseAgreementsAgreementClause]? = nil, signature: ShowcaseAgreementsAgreementSignature? = nil) {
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
    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.termsAccepted = try container.decode(Bool.self, forKey: .termsAccepted, fixedValue: true)
        self.withdrawn = try container.decodeIfPresent(Bool.self, forKey: .withdrawn, fixedValue: false)
        self.clause = try container.decodeIfPresent(ShowcaseAgreementsAgreementClause.self, forKey: .clause)
        self.clauses = try container.decodeIfPresent([ShowcaseAgreementsAgreementClause].self, forKey: .clauses)
        self.signature = try container.decodeIfPresent(ShowcaseAgreementsAgreementSignature.self, forKey: .signature)
    }
}
