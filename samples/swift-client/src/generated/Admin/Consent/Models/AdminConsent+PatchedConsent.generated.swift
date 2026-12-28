// ☠️☠️☠️ This is generated code, modify at your own risk
import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
public extension AdminConsentApi {
    struct PatchedConsent: Codable, Sendable, Hashable {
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
        /// Custom Encoding Method for `PatchableValue` fields
        public func encode(to encoder: any Encoder) throws {
            var codingContainer = encoder.container(keyedBy: Self.CodingKeys.self)
            if !self.email.isUnmodified {
                try codingContainer.encode(self.email, forKey: .email)
            }
            if !self.accepted.isUnmodified {
                try codingContainer.encode(self.accepted, forKey: .accepted)
            }
            if !self.nickname.isUnmodified {
                try codingContainer.encode(self.nickname, forKey: .nickname)
            }
            if !self.comment.isUnmodified {
                try codingContainer.encode(self.comment, forKey: .comment)
            }
        }
        public init(from decoder: any Decoder) throws {
            let codingContainer = try decoder.container(keyedBy: Self.CodingKeys.self)
            if codingContainer.contains(.email) {
                if try codingContainer.decodeNil(forKey: .email) {
                    self.email = .deleted
                } else {
                    self.email = try codingContainer.decode(PatchableValue<String>.self, forKey: .email)
                }
            } else {
                self.email = .unmodified
            }
            if codingContainer.contains(.accepted) {
                if try codingContainer.decodeNil(forKey: .accepted) {
                    self.accepted = .deleted
                } else {
                    self.accepted = try codingContainer.decode(PatchableValue<Bool>.self, forKey: .accepted)
                }
            } else {
                self.accepted = .unmodified
            }
            if codingContainer.contains(.nickname) {
                if try codingContainer.decodeNil(forKey: .nickname) {
                    self.nickname = .deleted
                } else {
                    self.nickname = try codingContainer.decode(PatchableValue<String>.self, forKey: .nickname)
                }
            } else {
                self.nickname = .unmodified
            }
            if codingContainer.contains(.comment) {
                if try codingContainer.decodeNil(forKey: .comment) {
                    self.comment = .deleted
                } else {
                    self.comment = try codingContainer.decode(PatchableValue<String>.self, forKey: .comment)
                }
            } else {
                self.comment = .unmodified
            }
        }
        /// Reset all patchable fields to `unmodified`
        public mutating func resetPatchableFields() {
            self.email = .unmodified
            self.accepted = .unmodified
            self.nickname = .unmodified
            self.comment = .unmodified
        }
        public func isUnmodified() -> Bool {
            return self.email.isUnmodified &&
            self.accepted.isUnmodified &&
            self.nickname.isUnmodified &&
            self.comment.isUnmodified
        }
    }
}