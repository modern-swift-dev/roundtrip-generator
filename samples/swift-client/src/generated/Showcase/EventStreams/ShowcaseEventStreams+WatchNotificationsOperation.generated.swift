// ☠️☠️☠️ This is generated code, modify at your own risk
import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
public extension ShowcaseEventStreamsApi {
    struct WatchNotificationsOperation: Sendable {
        public struct Request: URLRequestConvertible, Equatable, Sendable {
            public var channel: String?
            public var lastEventId: String?
            public var requestPath: String {
                "/showcase/events/notifications"
            }
            public var httpHeaders: [String: String] {
                var values: [String: String] = [:]
                if let __api0LastEventIdValue = self.lastEventId, !__api0LastEventIdValue.isEmpty {
                    values["Last-Event-ID"] = __api0LastEventIdValue
                }

                return values
            }
            public var queryParameters: [String: any FormEncodable] {
                var values: [String: any FormEncodable] = [:]
                if let __api0ChannelValue = self.channel {
                    values["channel"] = __api0ChannelValue
                }
                return values
            }
            public init(channel: String? = nil, lastEventId: String? = nil) {
                self.channel = channel
                self.lastEventId = lastEventId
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
                        request.accept(mimeType: "text/event-stream")
                    }
                try request.addHeaders(httpHeaders)


                    return request
            }
        }
        public enum Event: Sendable {
            case notification(ShowcaseApi.NotificationEnvelope)
            case heartbeat

                /// Decodes a server-sent event, or returns `nil` for an event name the operation does not declare.
                public init?(serverSentEvent: ServerSentEvent, decoder: JSONDecoder) throws {
                    switch serverSentEvent.event {
                    case "notification":
                        self = try .notification(serverSentEvent.decodedData(decoder: decoder))
                    case "heartbeat":
                        self = .heartbeat
                                default:
                                    return nil
                    }
                }
        }
    }
}