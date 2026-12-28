// ☠️☠️☠️ This is generated code, modify at your own risk
import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
public extension TenantProjectApi {
    struct ListOperation: Sendable {
        public struct Request: URLRequestConvertible, Equatable, Sendable {
            public let tenantId: String
            public var status: [TenantApi.TenantStatus]?
            public var includeArchived: Bool?
            public var requestPath: String {
                "/project"
            }
            public var httpHeaders: [String: String] {
                var values: [String: String] = [:]
                let __api0TenantIdValue = self.tenantId
                values["X-Tenant-Id"] = __api0TenantIdValue

                return values
            }
            public var queryParameters: [String: any FormEncodable] {
                var values: [String: any FormEncodable] = [:]
                if let __api0StatusValue = self.status {
                    values["status"] = __api0StatusValue.map {
                    $0.rawValue.formEncodableValue()
                } .joined(separator: ",")
                }
                if let __api1IncludeArchivedValue = self.includeArchived {
                    values["include_archived"] = String(describing: __api1IncludeArchivedValue)
                }
                return values
            }
            public init(tenantId: String, status: [TenantApi.TenantStatus]? = [.active], includeArchived: Bool? = false) {
                self.tenantId = tenantId
                self.status = status
                self.includeArchived = includeArchived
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
                var request = try URLRequest(url: url, queryParams: queryParameters)
                    request.httpMethod = "GET"
                    let httpHeaders = self.httpHeaders
                    let hasExplicitAccept = httpHeaders.keys.contains {
                        $0.lowercased() == "accept"
                    }
                    if !hasExplicitAccept {
                        request.accept(mimeType: "application/json")
                    }
                try request.addHeaders(httpHeaders)


                    return request
            }
        }
        public typealias Response = [IdentifiedProject]
    }
}