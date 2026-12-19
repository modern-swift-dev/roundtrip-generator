import Foundation

/// `ApiResponseBody` allows you to configure the `response` body of your http response.
public enum ApiResponseBody: Sendable {
    /// `none`, meaning that the response has no body.
    case none

    /// `binary`, meaning that the data received is binary, and of expected mime-type
    ///
    /// - parameter mimeType: The mime-type of the body.
    case binary(mimeType: String)

    /// `json` meaning that the data-type is plain old JSON codable
    ///
    /// - parameter dataType: The ApiTypeSchema.
    case json(ApiTypeSchema?)

    /// `eventStream`, meaning that the response is delivered as server-sent events.
    ///
    /// - parameter stream: The declared stream events.
    case eventStream(ApiEventStream)

    /// Declares an event-stream response from a list of events.
    public static func eventStream(resumable: Bool = false, events: [ApiStreamEvent]) -> ApiResponseBody {
        .eventStream(ApiEventStream(resumable: resumable, events: events))
    }

    /// Declares an event-stream response using a typed collection of events.
    public static func eventStream(
        resumable: Bool = false,
        @ApiCollectionBuilder<ApiStreamEvent> _ events: () -> [ApiStreamEvent],
    ) -> ApiResponseBody {
        .eventStream(ApiEventStream(resumable: resumable, events: events()))
    }

    /// The declared event stream, or `nil` when the response is not an event stream.
    public var eventStream: ApiEventStream? {
        if case let .eventStream(stream) = self {
            stream
        } else {
            nil
        }
    }

    public var dataType: ApiTypeSchema? {
        switch self {
            case let .json(type):
                type
            default:
                nil
        }
    }

    /// Every schema the response carries: the JSON body, or the data of each stream event.
    public var dataTypes: [ApiTypeSchema] {
        switch self {
            case let .json(type):
                [type].compactMap(\.self)
            case let .eventStream(stream):
                stream.events.compactMap(\.dataType)
            case .none,
                 .binary:
                []
        }
    }

    public var mimeType: String {
        switch self {
            case let .binary(mimeType):
                mimeType
            case .json:
                "application/json"
            case .eventStream:
                "text/event-stream"
            default:
                "*/*"
        }
    }
}
