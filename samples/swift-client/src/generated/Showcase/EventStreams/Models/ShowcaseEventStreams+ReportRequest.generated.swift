import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
// ☠️☠️☠️ This is generated code, modify at your own risk
public extension ShowcaseEventStreamsApi {
    struct ReportRequest: Codable, Sendable {
        public var query: String
        public var rowLimit: Int?
        public init(query: String, rowLimit: Int? = nil) {
            self.query = query
            self.rowLimit = rowLimit
        }
        public enum CodingKeys: String, CodingKey {
            case query
            case rowLimit = "row_limit"
        }
    }
}