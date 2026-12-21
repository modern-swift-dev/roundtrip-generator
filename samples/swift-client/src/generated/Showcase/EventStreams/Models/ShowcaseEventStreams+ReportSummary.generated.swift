import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
// ☠️☠️☠️ This is generated code, modify at your own risk
public extension ShowcaseEventStreamsApi {
    struct ReportSummary: Codable, Sendable {
        public var rowCount: Int64
        public var completedAt: Date
        public init(rowCount: Int64, completedAt: Date) {
            self.rowCount = rowCount
            self.completedAt = completedAt
        }
        public enum CodingKeys: String, CodingKey {
            case rowCount = "row_count"
            case completedAt = "completed_at"
        }
    }
}