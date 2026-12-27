// ☠️☠️☠️ This is generated code, modify at your own risk
import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
public extension ShowcaseParametersApi {
    struct TimeEcho: Codable, Sendable {
        public var days: [TimelessDate]
        public var times: [Time]
        public init(days: [TimelessDate], times: [Time]) {
            self.days = days
            self.times = times
        }
        public enum CodingKeys: String, CodingKey {
            case days
            case times
        }
    }
}