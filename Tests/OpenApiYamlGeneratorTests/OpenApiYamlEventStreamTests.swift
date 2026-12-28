import Foundation
import GeneratorModels
import OpenApiYamlGenerator
import Testing

struct OpenApiYamlEventStreamTests {
    private let delta = ApiTypeSchema.object(typeName: "Delta", properties: [.string("text")])

    private func package(events: [ApiStreamEvent], resumable: Bool = false) -> ApiPackage {
        let watch = ApiOperation.get(
            name: "watch",
            path: .relative("/watch"),
            security: .unsecured,
            events: .eventStream(resumable: resumable, events: events),
        )
        return ApiPackage(name: "Streams", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Live", definitions: [ApiService(name: "Feed", operations: [watch], references: [delta])])
        ])
    }

    @Test func `event stream responses document one item schema per stream event`() throws {
        let events = [ApiStreamEvent("text_delta", delta.asRef, propertyName: "textDelta"), ApiStreamEvent("heartbeat")]

        let yaml = try OpenApiYamlPackageGenerator(package: package(events: events)).generatedFile().contents

        #expect(yaml.contains("""
                  content:
                    text/event-stream:
                      itemSchema:
                        oneOf:
                          -
                            title: "text_delta"
                            type: "object"
                            properties:
                              event:
                                type: "string"
                                const: "text_delta"
                              data:
                                type: "string"
                                contentMediaType: "application/json"
                                contentSchema:
                                  $ref: "#/components/schemas/Delta"
                            required:
                              - "event"
                              - "data"
                          -
                            title: "heartbeat"
                            type: "object"
                            properties:
                              event:
                                type: "string"
                                const: "heartbeat"
                            required:
                              - "event"
        """))
        #expect(!yaml.contains("application/json:"))
        #expect(!yaml.contains("Last-Event-ID"))
        #expect(yaml.contains("""
          schemas:
            "Delta":
              type: "object"
        """))
    }

    @Test func `resumable event streams document the event id and the Last-Event-ID request header`() throws {
        let events = [ApiStreamEvent("heartbeat")]

        let yaml = try OpenApiYamlPackageGenerator(package: package(events: events, resumable: true)).generatedFile().contents

        #expect(yaml.contains("""
              parameters:
                -
                  name: "Last-Event-ID"
                  in: "header"
                  required: false
                  schema:
                    type: "string"
        """))
        #expect(yaml.contains("""
                          -
                            title: "heartbeat"
                            type: "object"
                            properties:
                              event:
                                type: "string"
                                const: "heartbeat"
                              id:
                                type: "string"
                            required:
                              - "event"
        """))
    }

    @Test func `event streams are documented for every acceptable status while public errors stay JSON`() throws {
        let failure = ApiTypeSchema.object(typeName: "Failure", properties: [.string("code")])
        let watch = ApiOperation.get(
            name: "watch",
            path: .relative("/watch"),
            security: .unsecured,
            events: .eventStream(events: [ApiStreamEvent("heartbeat")]),
            acceptableStatuses: [200, 202],
            publicErrors: [.init(status: 409, response: .json(failure.asRef))],
        )
        let package = ApiPackage(name: "Streams", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Live", definitions: [ApiService(name: "Feed", operations: [watch], references: [failure])])
        ])

        let yaml = try OpenApiYamlPackageGenerator(package: package).generatedFile().contents

        #expect(yaml.components(separatedBy: "text/event-stream:").count - 1 == 2)
        #expect(yaml.contains("""
                "409":
                  description: "Conflict"
                  content:
                    application/json:
                      schema:
                        $ref: "#/components/schemas/Failure"
        """))
    }

    @Test func `openapi validates event streams before generation`() {
        #expect(throws: ApiEventStreamError.invalid(operationName: "Watch", violation: .noEvents)) {
            try OpenApiYamlPackageGenerator(package: package(events: [])).generatedFiles()
        }
    }
}
