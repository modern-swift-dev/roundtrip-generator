import Foundation
import GeneratorModels
import Testing

struct ApiEventStreamValidationTests {
    private let delta = ApiTypeSchema.object(typeName: "Delta", properties: [.string("text")])

    private func package(_ operations: ApiOperation...) -> ApiPackage {
        ApiPackage(name: "Streams", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Live", definitions: [ApiService(name: "Feed", operations: operations)])
        ], references: [delta])
    }

    @Test func `a well formed event stream is valid`() {
        let operation = ApiOperation.post(name: "generate", path: .relative("/generate"), request: delta.asRef, events: .eventStream {
            ApiStreamEvent("delta", delta.asRef)
            ApiStreamEvent("tool_call", delta.asRef, propertyName: "toolCall")
            ApiStreamEvent("done")
        }, acceptableStatuses: [200, 202])

        #expect(throws: Never.self) {
            try package(operation).validateEventStreams()
        }
    }

    @Test func `an event stream must declare events`() {
        let operation = ApiOperation.get(name: "watch", path: .relative("/watch"), events: .eventStream(events: []))

        #expect(throws: ApiEventStreamError.invalid(operationName: "Watch", violation: .noEvents)) {
            try package(operation).validateEventStreams()
        }
    }

    @Test(arguments: ["", "row\nready", "row\rready"])
    func `event wire names must fit on one event line`(rawName: String) {
        let operation = ApiOperation.get(name: "watch", path: .relative("/watch"), events: .eventStream {
            ApiStreamEvent(rawName, delta.asRef, propertyName: "row")
        })

        #expect(throws: ApiEventStreamError.invalid(operationName: "Watch", violation: .unframableRawName(rawName))) {
            try package(operation).validateEventStreams()
        }
    }

    @Test func `event wire names must be unique`() {
        let operation = ApiOperation.get(name: "watch", path: .relative("/watch"), events: .eventStream {
            ApiStreamEvent("delta", delta.asRef)
            ApiStreamEvent("delta", propertyName: "emptyDelta")
        })

        #expect(throws: ApiEventStreamError.invalid(operationName: "Watch", violation: .duplicateRawName("delta"))) {
            try package(operation).validateEventStreams()
        }
    }

    @Test func `event mapped names must be unique`() {
        let operation = ApiOperation.get(name: "watch", path: .relative("/watch"), events: .eventStream {
            ApiStreamEvent("tool_call", delta.asRef, propertyName: "toolCall")
            ApiStreamEvent("toolCall")
        })

        #expect(throws: ApiEventStreamError.invalid(operationName: "Watch", violation: .duplicatePropertyName("toolCall"))) {
            try package(operation).validateEventStreams()
        }
    }

    @Test(arguments: [("tool_call", "toolCall"), ("delta", "Delta"), ("row-ready", "row_ready")])
    func `event mapped names must not collide once a target applies its naming`(first: String, second: String) {
        let operation = ApiOperation.get(name: "watch", path: .relative("/watch"), events: .eventStream {
            ApiStreamEvent(first, delta.asRef)
            ApiStreamEvent(second)
        })

        #expect(throws: ApiEventStreamError.invalid(operationName: "Watch", violation: .duplicatePropertyName(second))) {
            try package(operation).validateEventStreams()
        }
    }

    @Test func `a public error cannot be an event stream`() {
        let operation = ApiOperation.get(
            name: "lookup",
            path: .relative("/lookup"),
            response: delta.asRef,
            publicErrors: [.init(status: 409, response: .eventStream { ApiStreamEvent("conflict") })],
        )

        #expect(throws: ApiEventStreamError.invalid(operationName: "Lookup", violation: .notMainResponse(status: 409))) {
            try package(operation).validateEventStreams()
        }
    }

    @Test func `a success response override cannot be an event stream`() {
        let operation = ApiOperation.get(name: "lookup", path: .relative("/lookup"), response: delta.asRef, acceptableStatuses: [200, 202])
            .withSuccessResponse(status: 202, response: .eventStream { ApiStreamEvent("progress") })

        #expect(throws: ApiEventStreamError.invalid(operationName: "Lookup", violation: .notMainResponse(status: 202))) {
            try package(operation).validateEventStreams()
        }
    }

    @Test(arguments: [204, 205, 304, 302, 409, 101])
    func `an event stream rejects statuses that cannot carry a stream`(status: Int) {
        let operation = ApiOperation.get(
            name: "watch",
            path: .relative("/watch"),
            events: .eventStream { ApiStreamEvent("delta", delta.asRef) },
            acceptableStatuses: [200, status],
        )

        #expect(throws: ApiEventStreamError.invalid(operationName: "Watch", violation: .unstreamableStatus(status))) {
            try package(operation).validateEventStreams()
        }
    }

    @Test func `an event stream rejects client only statuses that cannot carry a stream`() {
        let operation = ApiOperation.get(name: "watch", path: .relative("/watch"), events: .eventStream {
            ApiStreamEvent("delta", delta.asRef)
        })
        .withClientOnlyAcceptableStatuses([304])

        #expect(throws: ApiEventStreamError.invalid(operationName: "Watch", violation: .unstreamableStatus(304))) {
            try package(operation).validateEventStreams()
        }
    }

    @Test func `event streams accept any request body kind`() {
        let requests: [ApiRequestBody] = [.none, .json(delta.asRef), .binary(), .file, .multiPart(["file"])]
        let operations = requests.enumerated().map { index, request in
            ApiOperation.post(
                name: "upload\(index)",
                path: .relative("/upload/\(index)"),
                requestType: request,
                responseType: .eventStream { ApiStreamEvent("progress") },
                acceptableStatuses: [200],
            )
        }

        #expect(throws: Never.self) {
            try ApiPackage(name: "Streams", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
                ApiModule(name: "Live", definitions: [ApiService(name: "Feed", operations: operations)])
            ]).validateEventStreams()
        }
    }

    @Test func `validation covers referenced modules`() {
        let operation = ApiOperation.get(name: "watch", path: .relative("/watch"), events: .eventStream(events: []))
        let package = ApiPackage(
            name: "Streams",
            targetDirUrl: URL(fileURLWithPath: "/unused"),
            modules: [],
            referencedModules: [ApiModule(name: "Parent", definitions: [ApiService(name: "Feed", operations: [operation])])],
        )

        #expect(throws: ApiEventStreamError.invalid(operationName: "Watch", violation: .noEvents)) {
            try package.validateEventStreams()
        }
    }
}
