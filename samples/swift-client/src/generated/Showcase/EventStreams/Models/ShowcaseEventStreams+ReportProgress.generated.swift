import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
// ☠️☠️☠️ This is generated code, modify at your own risk
public extension ShowcaseEventStreamsApi {
    struct ReportProgress: Codable, Sendable {
        public var percent: Double
        public init(percent: Double) {
            self.percent = percent
        }
        public enum CodingKeys: String, CodingKey {
            case percent
        }
    }
}