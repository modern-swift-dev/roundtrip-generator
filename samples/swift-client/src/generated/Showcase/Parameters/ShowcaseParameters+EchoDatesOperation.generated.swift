import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
// ☠️☠️☠️ This is generated code, modify at your own risk
public extension ShowcaseParametersApi {
    struct EchoDatesOperation: Sendable {
        public struct Request: URLRequestConvertible, Equatable, Sendable {
            public var pathDay: Date
            public var pathInstant: Date
            public var queryDay: Date
            public var queryInstant: Date?
            public var headerDay: Date?
            public var headerInstant: Date
            public var cookieDay: Date
            public var cookieInstant: Date?
            public var requestPath: String {
                let pathSegmentAllowedCharacters = CharacterSet.urlPathAllowed.subtracting(CharacterSet(charactersIn: "/:"))
                var path = "/showcase/parameters/dates/{path_day}/{path_instant}"
                path = path.replacingOccurrences(
                    of: "{path_day}",
                    with: Date.ISO8601FormatStyle().year().month().day().format(self.pathDay).addingPercentEncoding(withAllowedCharacters: pathSegmentAllowedCharacters) ?? Date.ISO8601FormatStyle().year().month().day().format(self.pathDay)
                )
                path = path.replacingOccurrences(
                    of: "{path_instant}",
                    with: JSONWireValue.text(of: self.pathInstant).addingPercentEncoding(withAllowedCharacters: pathSegmentAllowedCharacters) ?? JSONWireValue.text(of: self.pathInstant)
                )
                return path
            }
            public var httpHeaders: [String: String] {
                var values: [String: String] = [:]
                if let __api0HeaderDayValue = self.headerDay {
                    values["X-Day"] = Date.ISO8601FormatStyle().year().month().day().format(__api0HeaderDayValue)
                }
                let __api1HeaderInstantValue = self.headerInstant
                values["X-Instant"] = JSONWireValue.text(of: __api1HeaderInstantValue)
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
                let __api0CookieDayValue = self.cookieDay
                values["cookie_day"] = Date.ISO8601FormatStyle().year().month().day().format(__api0CookieDayValue)
                if let __api1CookieInstantValue = self.cookieInstant {
                    values["cookie_instant"] = JSONWireValue.text(of: __api1CookieInstantValue)
                }
                return values
            }
            public var queryParameters: [String: any FormEncodable] {
                var values: [String: any FormEncodable] = [:]
                let __api0QueryDayValue = self.queryDay
                values["query_day"] = Date.ISO8601FormatStyle().year().month().day().format(__api0QueryDayValue)
                if let __api1QueryInstantValue = self.queryInstant {
                    values["query_instant"] = JSONWireValue.text(of: __api1QueryInstantValue)
                }
                return values
            }
            public init(pathDay: Date, pathInstant: Date, queryDay: Date, queryInstant: Date? = nil, headerDay: Date? = nil, headerInstant: Date, cookieDay: Date, cookieInstant: Date? = nil) {
                self.pathDay = pathDay
                self.pathInstant = pathInstant
                self.queryDay = queryDay
                self.queryInstant = queryInstant
                self.headerDay = headerDay
                self.headerInstant = headerInstant
                self.cookieDay = cookieDay
                self.cookieInstant = cookieInstant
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
                for (key, value) in httpHeaders {
                    request.addHeader(value, name: key)
                }


                    return request
            }
        }
        public typealias Response = DateEcho
    }
}