import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
// ☠️☠️☠️ This is generated code, modify at your own risk
public extension AdminGroupApi {
    struct DeleteOperation: Sendable {
        public struct Request: URLRequestConvertible, Equatable, Sendable {
            public var groupId: Int64
            public var requestPath: String {
                let pathSegmentAllowedCharacters = CharacterSet.urlPathAllowed.subtracting(CharacterSet(charactersIn: "/:"))
                var path = "/group/{group_id}"
                path = path.replacingOccurrences(
                    of: "{group_id}",
                    with: String(self.groupId).addingPercentEncoding(withAllowedCharacters: pathSegmentAllowedCharacters) ?? String(self.groupId)
                )
                return path
            }
            public init(groupId: Int64) {
                self.groupId = groupId
            }
            public func buildRequest(baseUrl: URL?, encoder _: JSONEncoder) throws -> URLRequest {
                guard let baseUrl else {
                    throw ApiError.invalidURL
                }
                guard var components = URLComponents(url: baseUrl, resolvingAgainstBaseURL: true) else {
                    throw ApiError.invalidURL
                }
                if components.percentEncodedPath.hasSuffix("/") {
                    components.percentEncodedPath.removeLast()
                }
                components.percentEncodedPath += requestPath
                guard let url = components.url else {
                    throw ApiError.invalidURL
                }
                var request = try URLRequest(url: url, queryParams: nil)
                    request.httpMethod = "DELETE"
                    request.accept(mimeType: "*/*")



                    return request
            }
        }
    }
}