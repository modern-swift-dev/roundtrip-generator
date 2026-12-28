// ☠️☠️☠️ This is generated code, modify at your own risk
import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
public extension UploadsBodiesApi {
    struct Receipt: Codable, Sendable {
        public var id: String
        public init(id: String) {
            self.id = id
        }
        public enum CodingKeys: String, CodingKey {
            case id
        }
    }
}