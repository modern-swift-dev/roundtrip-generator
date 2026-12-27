// ☠️☠️☠️ This is generated code, modify at your own risk
import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
public extension ShowcaseParametersApi {
    struct EchoTimesOperation: Sendable {
        public struct Request: URLRequestConvertible, Sendable {
            public var pathTime: Time
            public var queryTime: Time
            public var headerTime: Time
            public var cookieTime: Time?
            public var body: TimeEcho
            public var requestPath: String {
                let pathSegmentAllowedCharacters = CharacterSet.urlPathAllowed.subtracting(CharacterSet(charactersIn: "/:"))
                var path = "/showcase/parameters/times/{path_time}"
                path = path.replacingOccurrences(
                    of: "{path_time}",
                    with: String(self.pathTime.formEncodableValue()).addingPercentEncoding(withAllowedCharacters: pathSegmentAllowedCharacters) ?? String(self.pathTime.formEncodableValue())
                )
                return path
            }
            public var httpHeaders: [String: String] {
                var values: [String: String] = [:]
                let __api0HeaderTimeValue = self.headerTime
                values["X-Time"] = String(__api0HeaderTimeValue.formEncodableValue())
                let cookieAllowedCharacters = CharacterSet.urlQueryAllowed.subtracting(CharacterSet(charactersIn: ";,= "))
                let cookieValues = httpCookies
                let cookies = cookieValues.keys.sorted().compactMap { name -> String? in
                    guard let encodedName = name.addingPercentEncoding(withAllowedCharacters: cookieAllowedCharacters),
                          let encodedValue = cookieValues[name]?.formEncodableValue().addingPercentEncoding(withAllowedCharacters: cookieAllowedCharacters) else {
                        return nil
                    }
                    return "\(encodedName)=\(encodedValue)"
                } .joined(separator: "; ")
                if !cookies.isEmpty {
                    values["Cookie"] = cookies
                }
                return values
            }
            public var httpCookies: [String: any FormEncodable] {
                var values: [String: any FormEncodable] = [:]
                if let __api0CookieTimeValue = self.cookieTime {
                    values["cookie_time"] = __api0CookieTimeValue
                }
                return values
            }
            public var queryParameters: [String: any FormEncodable] {
                var values: [String: any FormEncodable] = [:]
                let __api0QueryTimeValue = self.queryTime
                values["query_time"] = __api0QueryTimeValue
                return values
            }
            public init(pathTime: Time, queryTime: Time, headerTime: Time, cookieTime: Time? = nil, body: TimeEcho) {
                self.pathTime = pathTime
                self.queryTime = queryTime
                self.headerTime = headerTime
                self.cookieTime = cookieTime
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
                var request = try URLRequest(url: url, queryParams: queryParameters)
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
        public typealias Response = TimeEcho
    }
}