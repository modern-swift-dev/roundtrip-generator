import Foundation

/// One named message in a message channel, sent by the client or by the server.
///
/// The raw name is the wire name sent in the `type` field of the message's JSON text frame.
/// The data type, when present, describes the frame's `data` field; a message without a
/// data type carries no data.
public struct ApiChannelMessage: Sendable {
    /// The wire name, sent in the frame's `type` field.
    public let rawName: String

    /// The name used for the message in generated code.
    public let propertyName: String

    /// The schema of the message's JSON data, or `nil` for a message without data.
    public let dataType: ApiTypeSchema?

    /// - parameter rawName: The wire name, sent in the frame's `type` field. Ex: `member_typing`
    /// - parameter dataType: The schema of the message data. Omit it for a message without data.
    /// - parameter propertyName: The name used in generated code. Defaults to the wire name.
    public init(_ rawName: String, _ dataType: ApiTypeSchema? = nil, propertyName: String? = nil) {
        self.rawName = rawName
        self.propertyName = propertyName ?? rawName
        self.dataType = dataType
    }
}

/// The channel messages of an operation upgraded to a WebSocket.
public struct ApiMessageChannel: Sendable {
    /// The messages the client may send, in declaration order.
    public let clientMessages: [ApiChannelMessage]

    /// The messages the server may send, in declaration order.
    public let serverMessages: [ApiChannelMessage]

    /// Creates a message channel. Validation requires at least one message in each direction.
    public init(clientMessages: [ApiChannelMessage], serverMessages: [ApiChannelMessage]) {
        self.clientMessages = clientMessages
        self.serverMessages = serverMessages
    }

    /// Every schema the channel carries, client messages first.
    public var dataTypes: [ApiTypeSchema] {
        (clientMessages + serverMessages).compactMap(\.dataType)
    }

    /// Lowercase names of headers that generated servers ignore in `roundtrip.header.<name>.<value>` subprotocol entries.
    ///
    /// A page chooses these entries freely, while servers trust these headers because a browser or a proxy sets them.
    public static let reservedSubprotocolHeaders = [
        "cf-connecting-ip", "connection", "content-length", "cookie", "expect", "forwarded", "host", "keep-alive", "origin", "referer", "te",
        "trailer", "transfer-encoding", "true-client-ip", "upgrade", "via", "x-client-ip", "x-cluster-client-ip", "x-real-ip"
    ]

    /// Lowercase prefixes of further header names ignored like ``reservedSubprotocolHeaders``.
    public static let reservedSubprotocolHeaderPrefixes = ["proxy-", "sec-", "x-forwarded-"]
}
