// ☠️☠️☠️ This is generated code, modify at your own risk
import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
public extension ShowcaseRoutesApi {
    struct GetPostOperation: Sendable {
        public struct Request: URLRequestConvertible, Equatable, Sendable {
            public var owner: String
            public var id: String
            public var requestPath: String {
                let pathSegmentAllowedCharacters = CharacterSet.urlPathAllowed.subtracting(CharacterSet(charactersIn: "/:"))
                var path = "/showcase/routes/users/{owner}/posts/{id}"
                path = path.replacingOccurrences(
                    of: "{owner}",
                    with: String(self.owner).addingPercentEncoding(withAllowedCharacters: pathSegmentAllowedCharacters) ?? String(self.owner)
                )
                path = path.replacingOccurrences(
                    of: "{id}",
                    with: String(self.id).addingPercentEncoding(withAllowedCharacters: pathSegmentAllowedCharacters) ?? String(self.id)
                )
                return path
            }
            public init(owner: String, id: String) {
                self.owner = owner
                self.id = id
            }
            public func buildRequest(baseUrl: URL?, encoder _: JSONEncoder) throws -> URLRequest {
                // An empty value, "." or ".." would make the request reach another endpoint, even percent-encoded.
                guard Set(["", ".", ".."]).isDisjoint(with: [String(self.owner), String(self.id)]) else {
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