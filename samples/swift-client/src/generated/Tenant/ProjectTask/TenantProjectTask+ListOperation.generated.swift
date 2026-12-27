import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
// ☠️☠️☠️ This is generated code, modify at your own risk
public extension TenantProjectTaskApi {
    struct ListOperation: Sendable {
        public struct Request: URLRequestConvertible, Equatable, Sendable {
            public let tenantId: String
            public var projectId: String
            public var done: Bool?
            public var requestPath: String {
                let pathSegmentAllowedCharacters = CharacterSet.urlPathAllowed.subtracting(CharacterSet(charactersIn: "/:"))
                var path = "/project/{project_id}/task"
                path = path.replacingOccurrences(
                    of: "{project_id}",
                    with: String(self.projectId).addingPercentEncoding(withAllowedCharacters: pathSegmentAllowedCharacters) ?? String(self.projectId)
                )
                return path
            }
            public var httpHeaders: [String: String] {
                var values: [String: String] = [:]
                let __api0TenantIdValue = self.tenantId
                values["X-Tenant-Id"] = __api0TenantIdValue

                return values
            }
            public var queryParameters: [String: any FormEncodable] {
                var values: [String: any FormEncodable] = [:]
                if let __api0DoneValue = self.done {
                    values["done"] = String(describing: __api0DoneValue)
                }
                return values
            }
            public init(tenantId: String, projectId: String, done: Bool? = nil) {
                self.tenantId = tenantId
                self.projectId = projectId
                self.done = done
            }
            public func buildRequest(baseUrl: URL?, encoder _: JSONEncoder) throws -> URLRequest {
                // An empty value, "." or ".." would make the request reach another endpoint, even percent-encoded.
                guard Set(["", ".", ".."]).isDisjoint(with: [String(self.projectId)]) else {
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
                var request = try URLRequest(url: url, queryParams: queryParameters)
                    request.httpMethod = "GET"
                    let httpHeaders = self.httpHeaders
                    let hasExplicitAccept = httpHeaders.keys.contains {
                        $0.lowercased() == "accept"
                    }
                    if !hasExplicitAccept {
                        request.accept(mimeType: "application/json")
                    }
                for (key, value) in httpHeaders {
                    request.addHeader(value, name: key)
                }


                    return request
            }
        }
        public typealias Response = PagedResults<IdentifiedTask>
    }
}