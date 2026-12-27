import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
// ☠️☠️☠️ This is generated code, modify at your own risk
public extension ShowcaseSampleModelsApi {
    struct FollowRuntimeUrlOperation: Sendable {
        public struct Request: URLRequestConvertible, Equatable, Sendable {
            public var traceId: String?
            public var sampleSession: String?
            public var apiKey: String?
            public var requestPath: URL
            public var httpHeaders: [String: String] {
                var values: [String: String] = [:]
                if let __api0TraceIdValue = self.traceId {
                    values["X-Trace-Id"] = __api0TraceIdValue
                }
                if let __api1ApiKeyValue = self.apiKey {
                    values["Authorization"] = __api1ApiKeyValue
                }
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
                if let __api0SampleSessionValue = self.sampleSession {
                    values["sample_session"] = __api0SampleSessionValue
                }
                return values
            }
            public init(requestPath: URL, traceId: String? = nil, sampleSession: String? = nil, apiKey: String? = nil) {
                self.requestPath = requestPath
                self.traceId = traceId
                self.sampleSession = sampleSession
                self.apiKey = apiKey
            }
            public func buildRequest(baseUrl: URL?, encoder _: JSONEncoder) throws -> URLRequest {
                var request = try URLRequest(url: requestPath, queryParams: nil)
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
        public typealias Response = PagedResults<PrimitiveMatrix>
    }
}