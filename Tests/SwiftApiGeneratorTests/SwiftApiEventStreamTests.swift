import Foundation
import GeneratorModels
import SwiftApiGenerator
import Testing

struct SwiftApiEventStreamTests {
    private let notice = ApiTypeSchema.object(typeName: "Notice", properties: [.string("text")])

    private func watch(events: [ApiStreamEvent], resumable: Bool = false) -> ApiOperation {
        ApiOperation.get(name: "watch", path: .relative("/watch"), security: .unsecured, events: .eventStream(resumable: resumable, events: events))
    }

    private func package(watch: ApiOperation) -> ApiPackage {
        let status = ApiOperation.get(name: "status", path: .relative("/status"), security: .unsecured)
        return ApiPackage(name: "Streams", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Live", definitions: [ApiService(name: "Feed", operations: [status, watch], references: [notice])])
        ])
    }

    private func generatedFile(_ suffix: String, watch: ApiOperation) throws -> String {
        let files = try ApiPackageGenerator(package: package(watch: watch)).generatedFiles()
        return try #require(files.first { $0.relativePath.hasSuffix(suffix) }).contents.whitespaceCollapsed
    }

    @Test func `swift client generates a sendable event enum that decodes declared events`() throws {
        let code = try generatedFile("LiveFeed+WatchOperation.generated.swift", watch: watch(events: [
            ApiStreamEvent("notification", notice.asRef),
            ApiStreamEvent("row_ready", notice.asRef, propertyName: "row_ready"),
            ApiStreamEvent("heartbeat")
        ]))
        #expect(code.contains("public enum Event: Sendable {"))
        #expect(code.contains("case notification(Notice)"))
        #expect(code.contains("case rowReady(Notice)"))
        #expect(code.contains("case heartbeat /// Decodes"))
        #expect(code.contains("public init?(serverSentEvent: ServerSentEvent, decoder: JSONDecoder) throws {"))
        #expect(code.contains("""
                    case "notification":
                        self = try .notification(serverSentEvent.decodedData(decoder: decoder))
        """.whitespaceCollapsed))
        #expect(code.contains("""
                    case "row_ready":
                        self = try .rowReady(serverSentEvent.decodedData(decoder: decoder))
        """.whitespaceCollapsed))
        #expect(code.contains("""
                    case "heartbeat":
                        self = .heartbeat
                    default:
                        return nil
        """.whitespaceCollapsed))
    }

    @Test func `swift client opens streams through the rest client and maps them to events`() throws {
        let generate = ApiOperation.post(name: "generate", path: .relative("/reports"), security: .secured, request: notice.asRef, events: .eventStream {
            ApiStreamEvent("progress", notice.asRef)
        })
        let code = try generatedFile("LiveFeedApi.generated.swift", watch: generate)
        #expect(code.contains("""
        func generate( request: LiveFeedApi.GenerateOperation.Request ) async throws -> AsyncThrowingStream<LiveFeedApi.GenerateOperation.Event, any Error>
        """.whitespaceCollapsed))
        #expect(code.contains("""
        public func generate(request: GenerateOperation.Request) async throws -> AsyncThrowingStream<GenerateOperation.Event, any Error> {
            var adaptedRequest = request
            if adaptedRequest.apiKey.isEmpty {
                adaptedRequest.apiKey = try await client.requireApiKey()
            }
            let events = try await client.serverSentEvents(
                request: adaptedRequest,
                validStatusCode: [200]
            )
            // Capturing the client keeps its network session open while the stream is iterated.
            let client = self.client
            return .decoding(events) { serverSentEvent in
                try GenerateOperation.Event(serverSentEvent: serverSentEvent, decoder: client.decoder)
            }
        }
        """.whitespaceCollapsed))
    }

    @Test func `swift client sends the last event id and yields stream messages for resumable streams`() throws {
        let resumable = watch(events: [ApiStreamEvent("heartbeat")], resumable: true)
        let operation = try generatedFile("LiveFeed+WatchOperation.generated.swift", watch: resumable)
        #expect(operation.contains("public var lastEventId: String?"))
        #expect(operation.contains("public init(lastEventId: String? = nil)"))
        #expect(operation.contains("""
        if let __api0LastEventIdValue = self.lastEventId, !__api0LastEventIdValue.isEmpty {
            values["Last-Event-ID"] = __api0LastEventIdValue
        }
        """.whitespaceCollapsed))

        let service = try generatedFile("LiveFeedApi.generated.swift", watch: resumable)
        #expect(service.contains("""
        func watch( request: LiveFeedApi.WatchOperation.Request ) async throws -> AsyncThrowingStream<StreamMessage<LiveFeedApi.WatchOperation.Event>, any Error>
        """.whitespaceCollapsed))
        #expect(service.contains("""
            return .decoding(events) { serverSentEvent in
                try WatchOperation.Event(serverSentEvent: serverSentEvent, decoder: client.decoder).map {
                    StreamMessage(event: $0, id: serverSentEvent.id)
                }
            }
        """.whitespaceCollapsed))
    }

    @Test func `swift client rejects a last event id parameter that collides with a resumable stream`() {
        let resumable = ApiOperation.get(
            name: "watch", path: .relative("/watch"), security: .unsecured,
            parameters: [.header("Last-Event-ID", .string()).optional],
            events: .eventStream(resumable: true, events: [ApiStreamEvent("heartbeat")]),
        )
        #expect(throws: ApiValidationError.self) {
            try ApiPackageGenerator(package: package(watch: resumable)).generatedFiles()
        }
    }

    @Test func `swift client generates the stream support once when an operation streams events`() throws {
        let code = try generatedFile("EventStreams.generated.swift", watch: watch(events: [ApiStreamEvent("heartbeat")]))
        #expect(code.contains("public struct StreamMessage<Event: Sendable>: Sendable {"))
        #expect(code.contains("public let event: Event"))
        #expect(code.contains("public let id: String?"))
        #expect(code.contains("""
        static func decoding( _ events: sending ServerSentEvents, transform: @escaping @Sendable (ServerSentEvent) throws -> Element? ) -> AsyncThrowingStream<Element, any Error>
        """.whitespaceCollapsed))
        #expect(code.contains("continuation.onTermination = { _ in task.cancel() }"))
        #expect(code.contains("throw ApiError.responseDecodingFailed(data, error)"))

        let poll = ApiOperation.get(name: "poll", path: .relative("/poll"), security: .unsecured)
        let files = try ApiPackageGenerator(package: package(watch: poll)).generatedFiles()
        #expect(!files.contains { $0.relativePath.hasSuffix("EventStreams.generated.swift") })
    }

    @Test func `swift client imports and declares the data types of stream events`() throws {
        let code = try generatedFile("LiveFeed+WatchOperation.generated.swift", watch: watch(events: [
            ApiStreamEvent("inline", .object(typeName: "InlineNotice", properties: [.string("text")], imports: ["ExternalKit"]))
        ]))
        #expect(code.contains("import ExternalKit"))
        #expect(code.contains("public struct InlineNotice: Codable, Sendable"))
        #expect(code.contains("case inline(InlineNotice)"))
    }

    @Test(arguments: [ApiRequestBody.multiPart(["file"]), .file])
    func `swift client rejects event streams with upload request bodies`(request: ApiRequestBody) {
        let operation = ApiOperation(
            name: "Watch", method: .post, path: .relative("/watch"), security: .unsecured, parameters: [], request: request,
            response: .eventStream(events: [ApiStreamEvent("heartbeat")]), acceptableStatuses: [200], extraImports: [],
        )
        #expect(throws: ApiValidationError.self) {
            try ApiPackageGenerator(package: package(watch: operation)).generatedFiles()
        }
    }

    @Test func `swift client validates event streams before generation`() {
        let package = package(watch: watch(events: []))
        #expect(throws: ApiEventStreamError.invalid(operationName: "Watch", violation: .noEvents)) {
            try ApiPackageGenerator(package: package).generatedFiles()
        }
    }

    @Test func `swift client ignores backend only event streams`() {
        let package = package(watch: watch(events: [ApiStreamEvent("heartbeat")]).backendOnly())
        #expect(throws: Never.self) {
            try ApiPackageGenerator(package: package).generatedFiles()
        }
    }
}

private extension String {
    /// The code with every run of whitespace replaced by one space, so expectations ignore formatting.
    var whitespaceCollapsed: String {
        split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }
}
