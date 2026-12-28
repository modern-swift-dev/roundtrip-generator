// ☠️☠️☠️ This is generated code, modify at your own risk
import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
public extension ShowcaseNotesApi {
    struct NoteText: Codable, Sendable {
        public var text: String
        public init(text: String) {
            self.text = text
        }
        public enum CodingKeys: String, CodingKey {
            case text
        }
    }
}