import Foundation
import GeneratorModels
import SwiftVaporGenerator
import Testing

struct SwiftVaporEventStreamTests {
    private static let delta = ApiTypeSchema.object(typeName: "Delta", properties: [.string("text")])

    private func watch(resumable: Bool = false, events: [ApiStreamEvent]) -> ApiOperation {
        ApiOperation.get(
            name: "watch",
            path: .relative("/watch"),
            security: .unsecured,
            events: .eventStream(resumable: resumable, events: events),
        )
    }

    private func package(watch: ApiOperation) -> ApiPackage {
        let status = ApiOperation.get(name: "status", path: .relative("/status"), security: .unsecured)
        return ApiPackage(name: "Streams", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Live", definitions: [ApiService(name: "Feed", operations: [status, watch], references: [Self.delta])])
        ])
    }

    private func generatedFile(_ path: String, for package: ApiPackage) throws -> String {
        let files = try SwiftVaporApiPackageGenerator(package: package).generatedFiles()
        return try #require(files.first { $0.relativePath == path }).contents
    }

    @Test func `vapor generates a sendable event enum per stream operation`() throws {
        let package = package(watch: watch(events: [
            ApiStreamEvent("delta", Self.delta.asRef),
            ApiStreamEvent("tool_call", .string(), propertyName: "toolCall"),
            ApiStreamEvent("heartbeat")
        ]))

        let events = try generatedFile("Sources/App/Generated/Events/LiveFeedWatchOperationEvent.generated.swift", for: package)

        #expect(events.contains("public enum LiveFeedWatchOperationEvent: Sendable {"))
        #expect(events.contains("case delta(LiveFeedDelta)"))
        #expect(events.contains("case toolCall(String)"))
        #expect(events.contains("case heartbeat\n"))
        #expect(events.contains("extension LiveFeedWatchOperationEvent: GeneratedServerSentEventConvertible {"))
        #expect(events.contains("case let .delta(data):"))
        #expect(events.contains("try GeneratedServerSentEvent(name: \"delta\", data: data)"))
        #expect(events.contains("case let .toolCall(data):"))
        #expect(events.contains("try GeneratedServerSentEvent(name: \"tool_call\", data: data)"))
        #expect(events.contains("case .heartbeat:"))
        #expect(events.contains("GeneratedServerSentEvent(name: \"heartbeat\")"))
    }

    @Test func `vapor services return a stream of events that the controller streams`() throws {
        let package = package(watch: watch(events: [ApiStreamEvent("delta", Self.delta.asRef)]))

        let service = try generatedFile("Sources/App/Generated/Services/LiveFeedService.generated.swift", for: package)
        let controller = try generatedFile("Sources/App/Generated/Controllers/LiveFeedController.generated.swift", for: package)
        let request = try generatedFile("Sources/App/Generated/Requests/LiveFeedWatchOperationRequest.generated.swift", for: package)

        #expect(service.contains(
            "func watch(_ request: LiveFeedWatchOperationRequest) async throws -> GeneratedResponse<AsyncThrowingStream<LiveFeedWatchOperationEvent, any Error>>",
        ))
        #expect(controller.contains("return try GeneratedResponseEncoder.eventStream(serviceResponse, request: req, validStatusCodes: [200])"))
        #expect(!request.contains("lastEventId"))
    }

    @Test func `vapor resumable streams take the last event id and return stream messages`() throws {
        let package = package(watch: watch(resumable: true, events: [ApiStreamEvent("delta", Self.delta.asRef)]))

        let service = try generatedFile("Sources/App/Generated/Services/LiveFeedService.generated.swift", for: package)
        let controller = try generatedFile("Sources/App/Generated/Controllers/LiveFeedController.generated.swift", for: package)
        let request = try generatedFile("Sources/App/Generated/Requests/LiveFeedWatchOperationRequest.generated.swift", for: package)

        #expect(service.contains(
            "-> GeneratedResponse<AsyncThrowingStream<StreamMessage<LiveFeedWatchOperationEvent>, any Error>>",
        ))
        #expect(request.contains("public var lastEventId: String?"))
        #expect(controller.contains("let lastEventId = GeneratedRequestValueParser.optionalString(req.headers.first(name: \"Last-Event-ID\"))"))
        #expect(controller.contains("lastEventId: lastEventId"))
    }

    @Test func `vapor generates the schemas carried by stream events`() throws {
        let package = package(watch: watch(events: [ApiStreamEvent("delta", Self.delta.asRef)]))

        let model = try generatedFile("Sources/App/Generated/Models/LiveFeedDelta.generated.swift", for: package)

        #expect(model.contains("public struct LiveFeedDelta"))
    }

    @Test func `vapor rejects a resumable stream parameter named like the last event id`() {
        let watch = ApiOperation.get(
            name: "watch",
            path: .relative("/watch"),
            security: .unsecured,
            parameters: [.query("last_event_id", .string(), propertyName: "lastEventId").optional],
            events: .eventStream(resumable: true, events: [ApiStreamEvent("heartbeat")]),
        )
        #expect(throws: ApiValidationError.self) {
            try SwiftVaporApiPackageGenerator(package: package(watch: watch)).generatedFiles()
        }
    }

    @Test func `vapor rejects event data that is not sendable`() {
        let session = ApiTypeSchema.object(typeName: "Session", properties: [.string("token")], isValueType: false)
        let package = package(watch: watch(events: [ApiStreamEvent("session", session.asRef)]))
        #expect(throws: ApiValidationError.self) {
            try SwiftVaporApiPackageGenerator(package: package).generatedFiles()
        }
    }

    @Test func `vapor validates event streams before generation`() {
        let package = package(watch: watch(events: []))
        #expect(throws: ApiEventStreamError.invalid(operationName: "Watch", violation: .noEvents)) {
            try SwiftVaporApiPackageGenerator(package: package).generatedFiles()
        }
    }
}
