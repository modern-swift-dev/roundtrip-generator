// ☠️☠️☠️ This is generated code, modify at your own risk
import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
public extension ShowcaseEventStreamsApi {
    struct GenerateReportOperation: Sendable {
        public struct Request: URLRequestConvertible, Sendable {
            public var apiKey: String
            public var body: ReportRequest
            public var requestPath: String {
                "/showcase/events/reports"
            }
            public var httpHeaders: [String: String] {
                var values: [String: String] = [:]
                let __api0ApiKeyValue = self.apiKey
                values["Authorization"] = __api0ApiKeyValue

                return values
            }
            public init(apiKey: String = "", body: ReportRequest) {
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
                        request.accept(mimeType: "text/event-stream")
                    }
                try request.addHeaders(httpHeaders)
                request.contentType(mimeType: "application/json")
                try request.codableBody(JSONWireValue(body, encoder: encoder), encoder: encoder)
                    return request
            }
        }
        public enum Event: Sendable {
            case progress(ReportProgress)
            case rowReady(ReportRow)
            case completed(ReportSummary)
            case failed(ReportFailure)

                /// Decodes a server-sent event, or returns `nil` for an event name the operation does not declare.
                public init?(serverSentEvent: ServerSentEvent, decoder: JSONDecoder) throws {
                    switch serverSentEvent.event {
                    case "progress":
                        self = try .progress(serverSentEvent.decodedData(decoder: decoder))
                    case "row_ready":
                        self = try .rowReady(serverSentEvent.decodedData(decoder: decoder))
                    case "completed":
                        self = try .completed(serverSentEvent.decodedData(decoder: decoder))
                    case "failed":
                        self = try .failed(serverSentEvent.decodedData(decoder: decoder))
                                default:
                                    return nil
                    }
                }
        }
    }
}