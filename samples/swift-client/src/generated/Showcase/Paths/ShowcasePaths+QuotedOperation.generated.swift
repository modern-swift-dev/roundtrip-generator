// ☠️☠️☠️ This is generated code, modify at your own risk
import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
public extension ShowcasePathsApi {
    struct QuotedOperation: Sendable {
        public struct Request: URLRequestConvertible, Equatable, Sendable {
            public var requestPath: String {
                "/showcase/paths/%22%3C%3E%5B%5C%5D%5E%60%7C%7Bx%7D"
            }
            public init() {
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
                    request.httpMethod = "GET"
                    request.accept(mimeType: "application/json")



                    return request
            }
        }
        public typealias Response = RouteEcho
    }
}