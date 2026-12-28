// ☠️☠️☠️ This is generated code, modify at your own risk
import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
public extension ShowcaseSampleModelsApi {
    struct CreateNotificationOperation: Sendable {
        public struct Request: URLRequestConvertible, Sendable {
            public var idempotencyKey: String?
            public var apiKey: String
            public var body: ShowcaseApi.NotificationEnvelope
            public var requestPath: String {
                "/showcase/notifications"
            }
            public var httpHeaders: [String: String] {
                var values: [String: String] = [:]
                if let __api0IdempotencyKeyValue = self.idempotencyKey {
                    values["Idempotency-Key"] = __api0IdempotencyKeyValue
                }
                let __api1ApiKeyValue = self.apiKey
                values["Authorization"] = __api1ApiKeyValue

                return values
            }
            public init(idempotencyKey: String? = nil, apiKey: String = "", body: ShowcaseApi.NotificationEnvelope) {
                self.idempotencyKey = idempotencyKey
                self.apiKey = apiKey
                self.body = body
            }
            public func buildRequest(baseUrl: URL?, encoder: JSONEncoder) throws -> URLRequest {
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
                    request.httpMethod = "POST"
                    let httpHeaders = self.httpHeaders
                    let hasExplicitAccept = httpHeaders.keys.contains {
                        $0.lowercased() == "accept"
                    }
                    if !hasExplicitAccept {
                        request.accept(mimeType: "application/json")
                    }
                try request.addHeaders(httpHeaders)
                request.contentType(mimeType: "application/json")
                try request.codableBody(JSONWireValue(body, encoder: encoder), encoder: encoder)
                    return request
            }
        }
        public typealias Response = ShowcaseApi.NotificationEnvelope
    }
}