// ☠️☠️☠️ This is generated code, modify at your own risk
import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
public extension ShowcaseParametersApi {
    struct DateEcho: Codable, Sendable {
        public var dates: [Date]
        public init(dates: [Date]) {
            self.dates = dates
        }
        public enum CodingKeys: String, CodingKey {
            case dates
        }
    }
}