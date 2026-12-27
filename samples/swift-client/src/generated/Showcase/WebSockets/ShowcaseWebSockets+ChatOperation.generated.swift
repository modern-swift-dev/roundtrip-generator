import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
// ☠️☠️☠️ This is generated code, modify at your own risk
public extension ShowcaseWebSocketsApi {
    struct ChatOperation: Sendable {
        public struct Request: URLRequestConvertible, Equatable, Sendable {
            public var roomId: String
            public var nickname: String?
            public var clientVersion: String?
            public var apiKey: String
            public var requestPath: String {
                let pathSegmentAllowedCharacters = CharacterSet.urlPathAllowed.subtracting(CharacterSet(charactersIn: "/:"))
                var path = "/showcase/rooms/{room_id}/chat"
                path = path.replacingOccurrences(
                    of: "{room_id}",
                    with: String(self.roomId).addingPercentEncoding(withAllowedCharacters: pathSegmentAllowedCharacters) ?? String(self.roomId)
                )
                return path
            }
            public var httpHeaders: [String: String] {
                var values: [String: String] = [:]
                if let __api0ClientVersionValue = self.clientVersion {
                    values["X-Client-Version"] = __api0ClientVersionValue
                }
                let __api1ApiKeyValue = self.apiKey
                values["Authorization"] = __api1ApiKeyValue

                return values
            }
            public var queryParameters: [String: any FormEncodable] {
                var values: [String: any FormEncodable] = [:]
                if let __api0NicknameValue = self.nickname {
                    values["nickname"] = __api0NicknameValue
                }
                return values
            }
            public init(roomId: String, nickname: String? = nil, clientVersion: String? = nil, apiKey: String = "") {
                self.roomId = roomId
                self.nickname = nickname
                self.clientVersion = clientVersion
                self.apiKey = apiKey
            }
            public func buildRequest(baseUrl: URL?, encoder _: JSONEncoder) throws -> URLRequest {
                // An empty value, "." or ".." would make the request reach another endpoint, even percent-encoded.
                guard Set(["", ".", ".."]).isDisjoint(with: [String(self.roomId)]) else {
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
                        request.accept(mimeType: "*/*")
                    }
                for (key, value) in httpHeaders {
                    request.addHeader(value, name: key)
                }


                    return request
            }
        }
        public enum ClientMessage: MessageChannelClientMessage {
            case say(ChatDraft)
            case typing

                /// Encodes the message as its JSON text frame.
                public func frame(encoder: JSONEncoder) throws -> String {
                    switch self {
                    case let .say(data):
                        try MessageChannelFrame.encode(type: "say", data: data, encoder: encoder)
                    case .typing:
                        try MessageChannelFrame.encode(type: "typing", encoder: encoder)
                    }
                }
        }
        public enum ServerMessage: MessageChannelServerMessage {
            case accepted(ChatReceipt)
            case rejected(ChatRejection)
            case message(ChatMessage)
            case memberTyping(ChatMember)
            case roomClosing

                /// Decodes a JSON text frame, or returns `nil` for a message type the operation does not declare.
                public init?(frame: String, decoder: JSONDecoder) throws {
                    switch try MessageChannelFrame.type(of: frame, decoder: decoder) {
                    case "accepted":
                        self = try .accepted(MessageChannelFrame.data(of: frame, decoder: decoder))
                    case "rejected":
                        self = try .rejected(MessageChannelFrame.data(of: frame, decoder: decoder))
                    case "message":
                        self = try .message(MessageChannelFrame.data(of: frame, decoder: decoder))
                    case "member_typing":
                        self = try .memberTyping(MessageChannelFrame.data(of: frame, decoder: decoder))
                    case "room_closing":
                        self = .roomClosing
                                default:
                                    return nil
                    }
                }
        }
    }
}