// ☠️☠️☠️ This is generated code, modify at your own risk
import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
public extension UploadsBodiesApi {
    struct FileForArchiveOperation: Sendable {
        public struct Request: URLRequestConvertible, Equatable, Sendable {
            public var accept: String?
            public var contentType: String?
            public var body: URL
            public var requestPath: String {
                "/file/archive"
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
            public init(accept: String? = nil, contentType: String? = nil, body: URL) {
                self.accept = accept
                self.contentType = contentType
                self.body = body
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
                var request = try URLRequest(url: url, queryParams: nil)
                    request.httpMethod = "PUT"
                    let httpHeaders = self.httpHeaders
                    let hasExplicitAccept = httpHeaders.keys.contains {
                        $0.lowercased() == "accept"
                    }
                    if !hasExplicitAccept {
                        request.accept(mimeType: "application/zip")
                    }
                try request.addHeaders(httpHeaders)


                    return request
            }
        }
    }
}