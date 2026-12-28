// ☠️☠️☠️ This is generated code, modify at your own risk
import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
public extension UploadsBodiesApi {
    struct PartsForReceiptOperation: Sendable {
        public struct Request: URLRequestConvertible, MultipartBodyConvertible, Sendable {
            public var accept: String?
            public private(set) var body: [String: MultipartBody.Part] = [:]
            private var additionalBodyParts: [(String, MultipartBody.Part)] = []
            public mutating func setBodyPartFile(part: MultipartBody.Part) {
                body["file"] = part
                additionalBodyParts.removeAll {
                    $0.0 == "file"
                }
            }

public mutating func appendBodyPartFile(part: MultipartBody.Part) {
    if body["file"] == nil {
        body["file"] = part
    } else {
        additionalBodyParts.append(("file", part))
    }
}
            public var requestPath: String {
                "/parts/receipt"
            }
            public var httpHeaders: [String: String] {
                var values: [String: String] = [:]
                if let __api0AcceptValue = self.accept {
                    values["Accept"] = __api0AcceptValue
                }

                return values
            }
            public init(accept: String? = nil) {
                self.accept = accept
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
                    request.httpMethod = "PATCH"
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
            public func multiPartBody(encoder _: JSONEncoder) throws -> MultipartBody {
                guard let builder = try MultipartBody.Builder() else {
                    throw ApiError.requestEncodingFailed
                }
                guard body["file"] != nil else {
                    throw ApiError.requestEncodingFailed
                }
                for (name, part) in body {
                    builder.addPart(name: name, part: part)
                }
                for (name, part) in additionalBodyParts {
                    builder.addPart(name: name, part: part)
                }
                return try builder.build()
            }
        }
        public typealias Response = Receipt
    }
}