import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
// ☠️☠️☠️ This is generated code, modify at your own risk
public extension TenantProjectApi {
    struct ArchiveOperation: Sendable {
        public struct Request: URLRequestConvertible, Sendable {
            public let tenantId: String
            public var projectId: String
            public var cascade: Bool?
            public var idempotencyKey: String
            public var apiKey: String
            public var requestPath: String {
                let pathSegmentAllowedCharacters = CharacterSet.urlPathAllowed.subtracting(CharacterSet(charactersIn: "/:"))
                var path = "/project/{project_id}/archive"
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
                let __api1IdempotencyKeyValue = self.idempotencyKey
                values["Idempotency-Key"] = __api1IdempotencyKeyValue
                let __api2ApiKeyValue = self.apiKey
                values["Authorization"] = __api2ApiKeyValue

                return values
            }
            public var queryParameters: [String: any FormEncodable] {
                var values: [String: any FormEncodable] = [:]
                if let __api0CascadeValue = self.cascade {
                    values["cascade"] = String(describing: __api0CascadeValue)
                }
                return values
            }
            public init(tenantId: String, projectId: String, cascade: Bool? = false, idempotencyKey: String, apiKey: String = "") {
                self.tenantId = tenantId
                self.projectId = projectId
                self.cascade = cascade
                self.idempotencyKey = idempotencyKey
                self.apiKey = apiKey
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
                    request.httpMethod = "POST"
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
        public typealias Response = IdObject
    }
}