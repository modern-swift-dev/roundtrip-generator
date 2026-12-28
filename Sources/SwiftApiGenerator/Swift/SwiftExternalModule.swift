/// A module whose types generated Swift code uses.
package enum SwiftExternalModule: String {
    case swift = "Swift"
    case concurrency = "_Concurrency"
    case foundation = "Foundation"
    /// Foundation's networking types, which are a module of their own on Linux.
    case foundationNetworking = "FoundationNetworking"
    case synchronization = "Synchronization"
    case combine = "Combine"
    case roundTrip = "RoundTrip"
    case roundTripREST = "RoundTripREST"
    case vapor = "Vapor"

    /// Whether one qualified name works on every platform.
    var canQualify: Bool {
        self != .foundationNetworking
    }

    /// Whether a file must import the module to use its name.
    var needsImport: Bool {
        self != .swift && self != .concurrency
    }
}

extension [String: SwiftExternalModule] {
    /// The types of other modules in a generated client. A type that is missing here breaks when a model has its name.
    package static let swiftClient = named([
        .foundationNetworking: ["URLRequest", "URLSession", "URLSessionWebSocketTask", "HTTPURLResponse", "URLResponse"],
        .combine: ["PassthroughSubject"],
        .roundTrip: [
            "ApiError", "ApiOperationResult", "ApiResponse", "FormEncodable", "MultipartBody", "MultipartBodyConvertible",
            "PatchableValue", "ServerSentEvent", "ServerSentEvents", "Time", "TimelessDate", "URLRequestConvertible",
            "WebSocketConnection"
        ],
        .roundTripREST: [
            "ApiKeyProvider", "BaseURLProvider", "DefaultHttpHeaderProvider", "Distance", "LocalizedData", "NetworkServiceProtocol",
            "PagedResults", "RestClient", "RestClientProtocol", "UnixTimestamp"
        ]
    ]).merging(standard) { own, _ in own }

    /// The types of other modules in a generated Vapor server. A type that is missing here breaks when a model has its name.
    package static let swiftVapor = named([
        .vapor: [
            "Abort", "Application", "AsyncBodyStreamWriter", "ByteBuffer", "ByteCount", "Content", "ContentConfiguration", "ContentDecoder",
            "Environment", "File", "HTTPHeaders", "HTTPMediaType", "HTTPResponseStatus", "LoggingSystem", "MultipartParser",
            "MultipartPart", "Request", "Response", "RoutesBuilder", "StorageKey", "URI", "WebSocket", "WebSocketMaxFrameSize"
        ]
    ]).merging(standard) { own, _ in own }

    private static let standard = named([
        .swift: [
            "Array", "BinaryFloatingPoint", "BinaryInteger", "Bool", "CaseIterable", "Character", "Codable", "CodingKey", "CodingUserInfoKey",
            "Comparable", "CustomDebugStringConvertible", "CustomStringConvertible", "Decodable", "Decoder", "DecodingError",
            "Dictionary", "Double", "Encodable", "Encoder", "EncodingError", "Equatable", "Error", "Float", "Hashable", "Hasher",
            "Identifiable", "Int", "Int16", "Int32", "Int64", "Int8", "KeyedDecodingContainer", "KeyedEncodingContainer",
            "KeyedEncodingContainerProtocol", "LosslessStringConvertible", "Never", "ObjectIdentifier", "Optional", "RawRepresentable",
            "Result", "Sendable", "Set", "SingleValueEncodingContainer", "String", "Substring", "UInt", "UInt16", "UInt32", "UInt64",
            "UInt8", "UnkeyedEncodingContainer", "Void"
        ],
        .concurrency: ["AsyncSequence", "AsyncThrowingStream", "CancellationError", "Task"],
        .synchronization: ["Mutex"],
        .foundation: [
            "Calendar", "CharacterSet", "CocoaError", "Data", "Date", "DateFormatter", "DateInterval", "Decimal",
            "ISO8601DateFormatter", "JSONDecoder", "JSONEncoder", "Locale", "LocalizedError", "NSLock", "POSIXError", "Progress",
            "TimeInterval", "TimeZone", "URL", "URLComponents", "UUID"
        ]
    ])

    private static func named(_ types: [SwiftExternalModule: [String]]) -> Self {
        types.reduce(into: [:]) { names, entry in
            for type in entry.value {
                names[type] = entry.key
            }
        }
    }
}
