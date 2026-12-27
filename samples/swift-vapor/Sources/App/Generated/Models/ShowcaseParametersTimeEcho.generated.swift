// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public struct ShowcaseParametersTimeEcho: Codable, Sendable {
    public var days: [TimelessDate]
    public var times: [Time]
    public init(days: [TimelessDate], times: [Time]) {
        self.days = days
        self.times = times
    }
}
