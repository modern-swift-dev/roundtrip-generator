// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public struct ShowcaseParametersEchoDatesOperationRequest: Sendable {
    public var pathDay: Date
    public var pathInstant: Date
    public var queryDay: Date
    public var queryInstant: Date?
    public var headerDay: Date?
    public var headerInstant: Date
    public var cookieDay: Date
    public var cookieInstant: Date?
    public init(pathDay: Date, pathInstant: Date, queryDay: Date, queryInstant: Date?, headerDay: Date?, headerInstant: Date, cookieDay: Date, cookieInstant: Date?) {
        self.pathDay = pathDay
        self.pathInstant = pathInstant
        self.queryDay = queryDay
        self.queryInstant = queryInstant
        self.headerDay = headerDay
        self.headerInstant = headerInstant
        self.cookieDay = cookieDay
        self.cookieInstant = cookieInstant
    }
}
