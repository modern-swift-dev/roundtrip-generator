// ☠️☠️☠️ This is generated code, modify at your own risk
import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
public extension ShowcaseSampleModelsApi {
    enum SampleScore: Int, Codable, CaseIterable, Sendable, Identifiable {
        case low = 10
        case medium = 50
        case high = 100
        public var id: Int {
            rawValue
        }
    }
}