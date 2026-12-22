import Foundation

/// One named message in an event stream.
///
/// The raw name is the wire name sent in the SSE `event:` field. The data type,
/// when present, describes the event's JSON-encoded `data:` payload; an event
/// without a data type carries no data.
public struct ApiStreamEvent: Sendable {
    /// The wire name, sent in the SSE `event:` field.
    public let rawName: String

    /// The name used for the event in generated code.
    public let propertyName: String

    /// The schema of the JSON-encoded event data, or `nil` for an event without data.
    public let dataType: ApiTypeSchema?

    /// - parameter rawName: The wire name, sent in the SSE `event:` field. Ex: `tool_call`
    /// - parameter dataType: The schema of the event data. Omit it for an event without data.
    /// - parameter propertyName: The name used in generated code. Defaults to the wire name.
    public init(_ rawName: String, _ dataType: ApiTypeSchema? = nil, propertyName: String? = nil) {
        self.rawName = rawName
        self.propertyName = propertyName ?? rawName
        self.dataType = dataType
    }
}

/// The stream events of an operation response delivered as server-sent events.
public struct ApiEventStream: Sendable {
    /// Whether generated code exposes the SSE last event ID so applications can resume the stream.
    public let resumable: Bool

    /// The declared stream events, in declaration order.
    public let events: [ApiStreamEvent]

    /// Creates an event stream.
    ///
    /// - Parameters:
    ///   - resumable: Whether generated code exposes the SSE last event ID. Defaults to `false`.
    ///   - events: The stream events. Validation requires at least one.
    public init(resumable: Bool = false, events: [ApiStreamEvent]) {
        self.resumable = resumable
        self.events = events
    }

    /// Declares an event stream from a list of events.
    public static func eventStream(resumable: Bool = false, events: [ApiStreamEvent]) -> ApiEventStream {
        ApiEventStream(resumable: resumable, events: events)
    }

    /// Declares an event stream using a typed collection of events.
    public static func eventStream(
        resumable: Bool = false,
        @ApiCollectionBuilder<ApiStreamEvent> _ events: () -> [ApiStreamEvent],
    ) -> ApiEventStream {
        ApiEventStream(resumable: resumable, events: events())
    }
}
