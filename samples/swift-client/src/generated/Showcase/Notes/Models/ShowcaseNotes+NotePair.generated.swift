// ☠️☠️☠️ This is generated code, modify at your own risk
import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
public extension ShowcaseNotesApi {
    struct NotePair: Codable, Sendable {
        public var extra: ExtraNote
        public var same: SameNote
        public init(extra: ExtraNote, same: SameNote) {
            self.extra = extra
            self.same = same
        }
        public enum CodingKeys: String, CodingKey {
            case extra
            case same
        }
    }
}