// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public struct ShowcaseEventStreamsReportSummary: Codable, Sendable {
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
