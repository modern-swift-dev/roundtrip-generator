// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public struct ShowcaseParametersEchoTimesOperationRequest: Sendable {
    public var pathTime: Time
    public var queryTime: Time
    public var headerTime: Time
    public var cookieTime: Time?
    public var body: ShowcaseParametersTimeEcho
    public init(pathTime: Time, queryTime: Time, headerTime: Time, cookieTime: Time?, body: ShowcaseParametersTimeEcho) {
        self.pathTime = pathTime
        self.queryTime = queryTime
        self.headerTime = headerTime
        self.cookieTime = cookieTime
        self.body = body
    }
}
