import Foundation
import GeneratorModels
import Testing

struct ApiEventStreamTests {
    private let delta = ApiTypeSchema.object(typeName: "Delta", properties: [.string("text")])
    private let toolCall = ApiTypeSchema.object(typeName: "ToolCall", properties: [.string("name")])

    @Test func `get shorthand declares a builder event stream accepting 200`() throws {
        let operation = ApiOperation.get(
            name: "watch",
            path: .relative("/watch"),
            security: .unsecured,
            events: .eventStream(resumable: true) {
                ApiStreamEvent("delta", delta.asRef)
                ApiStreamEvent("tool_call", toolCall.asRef, propertyName: "toolCall")
                ApiStreamEvent("heartbeat")
            },
        )

        let stream = try #require(operation.response.eventStream)
        #expect(operation.method == .get)
        #expect(operation.acceptableStatuses == [200])
        #expect(stream.resumable)
        #expect(stream.events.map(\.rawName) == ["delta", "tool_call", "heartbeat"])
        #expect(stream.events.map(\.propertyName) == ["delta", "toolCall", "heartbeat"])
        #expect(stream.events.map(\.dataType) == [delta.asRef, toolCall.asRef, nil])
        #expect(operation.response.mimeType == "text/event-stream")
    }

    @Test func `body shorthands declare event streams with json requests accepting 200`() throws {
        let prompt = ApiTypeSchema.object(typeName: "Prompt", properties: [.string("text")])
        let events = ApiEventStream.eventStream(events: [ApiStreamEvent("delta", delta.asRef)])
        let operations = [
            ApiOperation.post(name: "generate", path: .relative("/generate"), request: prompt.asRef, events: events),
            ApiOperation.put(name: "replace", path: .relative("/replace"), request: prompt.asRef, events: events),
            ApiOperation.patch(name: "amend", path: .relative("/amend"), request: prompt.asRef, events: events),
            ApiOperation.delete(name: "purge", path: .relative("/purge"), request: prompt.asRef, events: events),
            ApiOperation.delete(name: "drop", path: .relative("/drop"), events: events)
        ]

        #expect(operations.map(\.method) == [.post, .put, .patch, .delete, .delete])
        #expect(operations.map(\.request.dataType) == [prompt.asRef, prompt.asRef, prompt.asRef, prompt.asRef, nil])
        #expect(operations.allSatisfy { $0.acceptableStatuses == [200] && $0.security == .secured })
        for operation in operations {
            let stream = try #require(operation.response.eventStream)
            #expect(!stream.resumable)
            #expect(stream.events.map(\.rawName) == ["delta"])
        }
    }

    @Test func `adapting the response leaves an event stream unchanged`() throws {
        let operation = ApiOperation.get(name: "watch", path: .relative("/watch"), events: .eventStream {
            ApiStreamEvent("delta", delta.asRef)
        })

        let adapted = operation.adaptingResponse { _ in toolCall.asRef }

        let stream = try #require(adapted.response.eventStream)
        #expect(stream.events.map(\.dataType) == [delta.asRef])
    }

    @Test func `client projection keeps schemas used by client event streams`() {
        let shared = ApiTypeSchema.object(typeName: "Shared", properties: [.string("name")])
        let backendOnly = ApiTypeSchema.object(typeName: "BackendOnly", properties: [.string("name")])
        let watch = ApiOperation.get(name: "watch", path: .relative("/watch"), security: .unsecured, events: .eventStream {
            ApiStreamEvent("update", shared.asRef)
            ApiStreamEvent("heartbeat")
        })
        let audit = ApiOperation.get(name: "audit", path: .relative("/audit"), security: .unsecured, events: .eventStream {
            ApiStreamEvent("update", shared.asRef)
            ApiStreamEvent("entry", backendOnly.asRef)
        }).backendOnly()
        let package = ApiPackage(name: "Streams", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Live", definitions: [ApiService(name: "Feed", operations: [watch, audit])])
        ], references: [shared, backendOnly])

        let projected = package.clientAudiencePackage

        #expect(projected.modules[0].definitions[0].operations.map(\.name) == [watch.name])
        #expect(projected.references.compactMap(\.uuid) == [shared].compactMap(\.uuid))
    }
}
