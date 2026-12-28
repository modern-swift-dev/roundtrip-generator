// ☠️☠️☠️ This is generated code, modify at your own risk
import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
public extension ShowcasePartialPathsApi {
    struct PriceOperation: Sendable {
        public struct Request: URLRequestConvertible, Equatable, Sendable {
            public var amount: String
            public var requestPath: String {
                let pathSegmentAllowedCharacters = CharacterSet.urlPathAllowed.subtracting(CharacterSet(charactersIn: "/:"))
                var path = "/showcase/paths/prices/$${amount}*"
                path = path.replacingOccurrences(
                    of: "{amount}",
                    with: String(self.amount).addingPercentEncoding(withAllowedCharacters: pathSegmentAllowedCharacters) ?? String(self.amount)
                )
                return path
            }
            public init(amount: String) {
                self.amount = amount
            }
            public func buildRequest(baseUrl: URL?, encoder _: JSONEncoder) throws -> URLRequest {
                // An empty value, "." or ".." would make the request reach another endpoint, even percent-encoded.
                guard Set(["", ".", ".."]).isDisjoint(with: [String(self.amount)]) else {
                    throw ApiError.invalidURL
                }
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