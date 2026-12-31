// ☠️☠️☠️ This is generated code, modify at your own risk
import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
public extension ShowcaseRoutesApi {
    struct GetTeamEntryOperation: Sendable {
        public struct Request: URLRequestConvertible, Equatable, Sendable {
            public var team: String
            public var kind: String
            public var entry: String
            public var requestPath: String {
                let pathSegmentAllowedCharacters = CharacterSet.urlPathAllowed.subtracting(CharacterSet(charactersIn: "/:"))
                var path = "/showcase/routes/teams/{team}/{kind}/{entry}"
                path = path.replacingOccurrences(
                    of: "{team}",
                    with: String(self.team).addingPercentEncoding(withAllowedCharacters: pathSegmentAllowedCharacters) ?? String(self.team)
                )
                path = path.replacingOccurrences(
                    of: "{kind}",
                    with: String(self.kind).addingPercentEncoding(withAllowedCharacters: pathSegmentAllowedCharacters) ?? String(self.kind)
                )
                path = path.replacingOccurrences(
                    of: "{entry}",
                    with: String(self.entry).addingPercentEncoding(withAllowedCharacters: pathSegmentAllowedCharacters) ?? String(self.entry)
                )
                return path
            }
            public init(team: String, kind: String, entry: String) {
                self.team = team
                self.kind = kind
                self.entry = entry
            }
            public func buildRequest(baseUrl: URL?, encoder _: JSONEncoder) throws -> URLRequest {
                // An empty value, "." or ".." would make the request reach another endpoint, even percent-encoded.
                guard Set(["", ".", ".."]).isDisjoint(with: [String(self.team), String(self.kind), String(self.entry)]) else {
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