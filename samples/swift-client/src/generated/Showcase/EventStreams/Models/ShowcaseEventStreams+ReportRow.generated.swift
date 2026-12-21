import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
// ☠️☠️☠️ This is generated code, modify at your own risk
public extension ShowcaseEventStreamsApi {
    struct ReportRow: Codable, Sendable {
        public var index: Int64
        public var value: String
        public init(index: Int64, value: String) {
            self.index = index
            self.value = value
        }
        public enum CodingKeys: String, CodingKey {
            case index
            case value
        }
    }
}