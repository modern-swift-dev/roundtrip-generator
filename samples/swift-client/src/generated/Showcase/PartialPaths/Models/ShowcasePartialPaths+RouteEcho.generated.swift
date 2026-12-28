// ☠️☠️☠️ This is generated code, modify at your own risk
import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
public extension ShowcasePartialPathsApi {
    struct RouteEcho: Codable, Sendable {
        public var operation: String
        public var values: [String]
        public init(operation: String, values: [String]) {
            self.operation = operation
            self.values = values
        }
        public enum CodingKeys: String, CodingKey {
            case operation
            case values
        }
    }
}