// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public struct ShowcaseEventStreamsGenerateReportOperationRequest: Sendable {
    public var apiKey: String
    public var body: ShowcaseEventStreamsReportRequest
    public init(apiKey: String, body: ShowcaseEventStreamsReportRequest) {
        self.apiKey = apiKey
        self.body = body
    }
}
