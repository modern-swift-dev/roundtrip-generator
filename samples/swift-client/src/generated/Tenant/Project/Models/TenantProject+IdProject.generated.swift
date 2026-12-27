// ☠️☠️☠️ This is generated code, modify at your own risk
import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
public extension TenantProjectApi {
    struct IdProject: Codable, Sendable {
        public var id: UUID
        public init(id: UUID) {
            self.id = id
        }
        public enum CodingKeys: String, CodingKey {
            case id
        }
    }
}