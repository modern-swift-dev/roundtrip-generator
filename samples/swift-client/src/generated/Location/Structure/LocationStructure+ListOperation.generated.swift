import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
// ☠️☠️☠️ This is generated code, modify at your own risk
public extension LocationStructureApi {
    struct ListOperation: Sendable {
        public struct Request: URLRequestConvertible, Equatable, Sendable {
            public var text: String?
            public var type: [StructureType]
            public var requestPath: String {
                "/structure"
            }
            public var queryParameters: [String: any FormEncodable] {
                var values: [String: any FormEncodable] = [:]
                if let __api0TextValue = self.text {
                    values["text"] = __api0TextValue
                }
                let __api1TypeValue = self.type
                if !__api1TypeValue.isEmpty {
                    values["type"] = __api1TypeValue.map {
                    $0.rawValue.formEncodableValue()
                } .joined(separator: ",")
                }
                return values
            }
            public init(text: String? = nil, type: [StructureType]) {
                self.text = text
                self.type = type
            }
            public func buildRequest(baseUrl: URL?, encoder _: JSONEncoder) throws -> URLRequest {
                guard let baseUrl else {
                    throw ApiError.invalidURL
                }
                var request = try URLRequest(
                    baseUrl: baseUrl,
                    path: requestPath,
                    queryParams: queryParameters
                )
                    request.httpMethod = "GET"
                    request.accept(mimeType: "application/json")



                    return request
            }
        }
        public typealias Response = PagedResults<IdentifiedStructure>
    }
}