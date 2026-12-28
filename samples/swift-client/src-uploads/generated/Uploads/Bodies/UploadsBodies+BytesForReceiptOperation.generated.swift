// ☠️☠️☠️ This is generated code, modify at your own risk
import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
public extension UploadsBodiesApi {
    struct BytesForReceiptOperation: Sendable {
        public struct Request: URLRequestConvertible, Equatable, Sendable {
            public var accept: String?
            public var contentType: String?
            public var body: Data
            public var requestPath: String {
                "/bytes/receipt"
            }
            public var httpHeaders: [String: String] {
                var values: [String: String] = [:]
                if let __api0AcceptValue = self.accept {
                    values["Accept"] = __api0AcceptValue
                }
                if let __api1ContentTypeValue = self.contentType {
                    values["Content-Type"] = __api1ContentTypeValue
                }

                return values
            }
            public init(accept: String? = nil, contentType: String? = nil, body: Data) {
                self.accept = accept
                self.contentType = contentType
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
                    request.httpMethod = "PATCH"
                    let httpHeaders = self.httpHeaders
                    let hasExplicitAccept = httpHeaders.keys.contains {
                        $0.lowercased() == "accept"
                    }
                    if !hasExplicitAccept {
                        request.accept(mimeType: "application/json")
                    }
                try request.addHeaders(httpHeaders)
                if request.value(forHTTPHeaderField: "Content-Type") == nil {
                    request.contentType(mimeType: "application/octet-stream")
                }
                request.httpBody = body
                    return request
            }
        }
        public typealias Response = Receipt
    }
}