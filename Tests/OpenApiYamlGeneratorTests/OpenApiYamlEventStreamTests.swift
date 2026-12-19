import Foundation
import GeneratorModels
import OpenApiYamlGenerator
import Testing

struct OpenApiYamlEventStreamTests {
    private func package(events: [ApiStreamEvent]) -> ApiPackage {
        let delta = ApiTypeSchema.object(typeName: "Delta", properties: [.string("text")])
        let watch = ApiOperation.get(name: "watch", path: .relative("/watch"), events: .eventStream(events: events))
        return ApiPackage(name: "Streams", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Live", definitions: [ApiService(name: "Feed", operations: [watch])])
        ], references: [delta])
    }

    @Test func `openapi rejects event streams as unsupported`() {
        #expect(throws: ApiEventStreamError.unsupported(operationName: "Watch", target: "OpenAPI")) {
            try OpenApiYamlPackageGenerator(package: package(events: [ApiStreamEvent("heartbeat")])).generatedFiles()
        }
    }

    @Test func `openapi validates event streams before generation`() {
        #expect(throws: ApiEventStreamError.invalid(operationName: "Watch", violation: .noEvents)) {
            try OpenApiYamlPackageGenerator(package: package(events: [])).generatedFiles()
        }
    }
}
