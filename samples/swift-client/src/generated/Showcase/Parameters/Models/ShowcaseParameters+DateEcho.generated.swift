import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
// ☠️☠️☠️ This is generated code, modify at your own risk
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