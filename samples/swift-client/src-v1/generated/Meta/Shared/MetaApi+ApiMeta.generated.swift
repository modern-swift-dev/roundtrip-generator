// ☠️☠️☠️ This is generated code, modify at your own risk
import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
public extension MetaApi {
    struct ApiMeta: Codable, Sendable {
        public var majors: [Int]
        public init(majors: [Int]) {
            self.majors = majors
        }
        public enum CodingKeys: String, CodingKey {
            case majors
        }
    }
}