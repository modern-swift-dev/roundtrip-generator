// ☠️☠️☠️ This is generated code, modify at your own risk
import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
public extension AdminConsentApi {
    struct PatchOperation: Sendable {
        public struct Request: URLRequestConvertible, Sendable {
            public var consentId: String
            public var body: PatchedConsent
            public var requestPath: String {
                let pathSegmentAllowedCharacters = CharacterSet.urlPathAllowed.subtracting(CharacterSet(charactersIn: "/:"))
                var path = "/consent/{consent_id}"
                path = path.replacingOccurrences(
                    of: "{consent_id}",
                    with: String(self.consentId).addingPercentEncoding(withAllowedCharacters: pathSegmentAllowedCharacters) ?? String(self.consentId)
                )
                return path
            }
            public init(consentId: String, body: PatchedConsent) {
                self.consentId = consentId
                self.body = body
            }
            public func buildRequest(baseUrl: URL?, encoder: JSONEncoder) throws -> URLRequest {
                // An empty value, "." or ".." would make the request reach another endpoint, even percent-encoded.
                guard Set(["", ".", ".."]).isDisjoint(with: [String(self.consentId)]) else {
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
                    request.httpMethod = "PATCH"
                    request.accept(mimeType: "application/json")

                request.contentType(mimeType: "application/json")
                try request.codableBody(JSONWireValue(body, encoder: encoder), encoder: encoder)
                    return request
            }
        }
        public typealias Response = IdConsent
    }
}