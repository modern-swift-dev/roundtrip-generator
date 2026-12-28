// ☠️☠️☠️ This is generated code, modify at your own risk
import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
public extension ShowcaseParametersApi {
    struct EchoNamesOperation: Sendable {
        public struct Request: URLRequestConvertible, Equatable, Sendable {
            public var service: String
            public var values: [String]
            public var security: String
            public var request: String?
            public var eventStreams: String
            public var client: String?
            public var cookies: String
            public var headers: String?
            public var apiKey: String
            public var requestPath: String {
                let pathSegmentAllowedCharacters = CharacterSet.urlPathAllowed.subtracting(CharacterSet(charactersIn: "/:"))
                var path = "/showcase/parameters/names/{service}"
                path = path.replacingOccurrences(
                    of: "{service}",
                    with: String(self.service).addingPercentEncoding(withAllowedCharacters: pathSegmentAllowedCharacters) ?? String(self.service)
                )
                return path
            }
            public var httpHeaders: [String: String] {
                var values: [String: String] = [:]
                let __api0EventStreamsValue = self.eventStreams
                values["X-Event-Streams"] = __api0EventStreamsValue
                if let __api1ClientValue = self.client {
                    values["X-Client"] = __api1ClientValue
                }
                let __api2ApiKeyValue = self.apiKey
                values["Authorization"] = __api2ApiKeyValue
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
                let __api0CookiesValue = self.cookies
                values["cookies"] = __api0CookiesValue
                if let __api1HeadersValue = self.headers {
                    values["headers"] = __api1HeadersValue
                }
                return values
            }
            public var queryParameters: [String: any FormEncodable] {
                var values: [String: any FormEncodable] = [:]
                let __api0ValuesValue = self.values
                values["values"] = __api0ValuesValue.joined(separator: ",")
                let __api1SecurityValue = self.security
                values["security"] = __api1SecurityValue
                if let __api2RequestValue = self.request {
                    values["request"] = __api2RequestValue
                }
                return values
            }
            public init(service: String, values: [String], security: String, request: String? = nil, eventStreams: String, client: String? = nil, cookies: String, headers: String? = nil, apiKey: String = "") {
                self.service = service
                self.values = values
                self.security = security
                self.request = request
                self.eventStreams = eventStreams
                self.client = client
                self.cookies = cookies
                self.headers = headers
                self.apiKey = apiKey
            }
            public func buildRequest(baseUrl: URL?, encoder _: JSONEncoder) throws -> URLRequest {
                // An empty value, "." or ".." would make the request reach another endpoint, even percent-encoded.
                guard Set(["", ".", ".."]).isDisjoint(with: [String(self.service)]) else {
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
                        request.accept(mimeType: "text/event-stream")
                    }
                try request.addHeaders(httpHeaders)


                    return request
            }
        }
        public enum Event: Sendable {
            case names([String])

                /// Decodes a server-sent event, or returns `nil` for an event name the operation does not declare.
                public init?(serverSentEvent: ServerSentEvent, decoder: JSONDecoder) throws {
                    switch serverSentEvent.event {
                    case "names":
                        self = try .names(serverSentEvent.decodedData(decoder: decoder))
                                default:
                                    return nil
                    }
                }
        }
    }
}