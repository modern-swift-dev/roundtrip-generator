// ☠️☠️☠️ This is generated code, modify at your own risk
import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
public extension AdminGroupApi {
    struct Group: Codable, Sendable {
        public var name: String
        public init(name: String) {
            self.name = name
        }
        public enum CodingKeys: String, CodingKey {
            case name
        }
    }
}