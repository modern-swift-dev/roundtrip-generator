// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public struct ShowcaseAgreementsAgreementClause: Codable, Sendable {
    public var accepted: Bool
    public init(accepted: Bool = true) {
        self.accepted = accepted
    }
    public enum CodingKeys: String, CodingKey {
        case accepted
    }
    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.accepted = try container.decode(Bool.self, forKey: .accepted, fixedValue: true)
    }
}
