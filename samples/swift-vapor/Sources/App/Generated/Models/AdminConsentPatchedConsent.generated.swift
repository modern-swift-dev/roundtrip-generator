// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public struct AdminConsentPatchedConsent: Codable, Sendable, Hashable {
    public var email: PatchableValue<String>
    public var accepted: PatchableValue<Bool>
    public var nickname: PatchableValue<String>
    public var comment: PatchableValue<String>
    public init(email: PatchableValue<String> = .unmodified, accepted: PatchableValue<Bool> = .unmodified, nickname: PatchableValue<String> = .unmodified, comment: PatchableValue<String> = .unmodified) {
        self.email = email
        self.accepted = accepted
        self.nickname = nickname
        self.comment = comment
    }
    public enum CodingKeys: String, CodingKey {
        case email
        case accepted
        case nickname
        case comment
    }
    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.email = try container.decodePatchable(PatchableValue<String>.self, forKey: .email)
        self.accepted = try container.decodePatchable(PatchableValue<Bool>.self, forKey: .accepted, fixedValue: true, acceptsNull: false)
        self.nickname = try container.decodePatchable(PatchableValue<String>.self, forKey: .nickname, acceptsNull: false)
        self.comment = try container.decodePatchable(PatchableValue<String>.self, forKey: .comment)
    }
    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encodePatchable(self.email, forKey: .email)
        try container.encodePatchable(self.accepted, forKey: .accepted)
        try container.encodePatchable(self.nickname, forKey: .nickname)
        try container.encodePatchable(self.comment, forKey: .comment)
    }
}
