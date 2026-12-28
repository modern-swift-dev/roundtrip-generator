// ☠️☠️☠️ This is generated code, modify at your own risk
import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
public extension ShowcaseTransportApi {
    struct UploadBinaryOperation: Sendable {
        public struct Request: URLRequestConvertible, Equatable, Sendable {
            public var contentMd5: String?
            public var apiKey: String
            public var body: Data
            public var requestPath: String {
                "/showcase/uploads/binary"
            }
            public var httpHeaders: [String: String] {
                var values: [String: String] = [:]
                if let __api0ContentMd5Value = self.contentMd5 {
                    values["Content-MD5"] = __api0ContentMd5Value
                }
                let __api1ApiKeyValue = self.apiKey
                values["Authorization"] = __api1ApiKeyValue

                return values
            }
            public init(contentMd5: String? = nil, apiKey: String = "", body: Data) {
                self.contentMd5 = contentMd5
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
                        request.accept(mimeType: "application/zip")
                    }
                try request.addHeaders(httpHeaders)
                request.contentType(mimeType: "application/octet-stream")
                request.httpBody = body
                    return request
            }
        }
    }
}