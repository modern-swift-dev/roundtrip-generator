// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public struct ShowcaseEventStreamsReportRequest: Codable, Sendable {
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
