// ☠️☠️☠️ This is generated code, modify at your own risk
import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
public extension ShowcaseParametersApi {
    struct EchoPartsOperation: Sendable {
        public struct Request: URLRequestConvertible, MultipartBodyConvertible, Sendable {
            public var apiKey: String
            public private(set) var body: [String: MultipartBody.Part] = [:]
            private var additionalBodyParts: [(String, MultipartBody.Part)] = []
            public mutating func setBodyPartService(part: MultipartBody.Part) {
                body["service"] = part
                additionalBodyParts.removeAll {
                    $0.0 == "service"
                }
            }

public mutating func appendBodyPartService(part: MultipartBody.Part) {
    if body["service"] == nil {
        body["service"] = part
    } else {
        additionalBodyParts.append(("service", part))
    }
}
            public mutating func setBodyPartSecurity(part: MultipartBody.Part) {
                body["security"] = part
                additionalBodyParts.removeAll {
                    $0.0 == "security"
                }
            }

public mutating func appendBodyPartSecurity(part: MultipartBody.Part) {
    if body["security"] == nil {
        body["security"] = part
    } else {
        additionalBodyParts.append(("security", part))
    }
}
            public mutating func setBodyPartEventStreams(part: MultipartBody.Part) {
                body["eventStreams"] = part
                additionalBodyParts.removeAll {
                    $0.0 == "eventStreams"
                }
            }

public mutating func appendBodyPartEventStreams(part: MultipartBody.Part) {
    if body["eventStreams"] == nil {
        body["eventStreams"] = part
    } else {
        additionalBodyParts.append(("eventStreams", part))
    }
}
            public var requestPath: String {
                "/showcase/parameters/names"
            }
            public var httpHeaders: [String: String] {
                var values: [String: String] = [:]
                let __api0ApiKeyValue = self.apiKey
                values["Authorization"] = __api0ApiKeyValue

                return values
            }
            public init(apiKey: String = "") {
                self.apiKey = apiKey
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
                    request.httpMethod = "POST"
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
                guard body["service"] != nil else {
                    throw ApiError.requestEncodingFailed
                }
                guard body["security"] != nil else {
                    throw ApiError.requestEncodingFailed
                }
                guard body["eventStreams"] != nil else {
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
        public typealias Response = [String]
    }
}