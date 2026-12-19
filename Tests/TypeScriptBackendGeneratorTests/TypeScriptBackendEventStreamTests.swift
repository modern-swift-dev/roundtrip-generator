import Foundation
import GeneratorModels
import Testing
import TypeScriptBackendGenerator

struct TypeScriptBackendEventStreamTests {
    private func watch(events: [ApiStreamEvent]) -> ApiOperation {
        ApiOperation.get(name: "watch", path: .relative("/watch"), security: .unsecured, events: .eventStream(events: events))
    }

    private func package(watch: ApiOperation) -> ApiPackage {
        let status = ApiOperation.get(name: "status", path: .relative("/status"), security: .unsecured)
        return ApiPackage(name: "Streams", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Live", definitions: [ApiService(name: "Feed", operations: [status, watch])])
        ])
    }

    @Test func `express backend rejects event streams as unsupported`() {
        let package = package(watch: watch(events: [ApiStreamEvent("heartbeat")]))
        #expect(throws: ApiEventStreamError.unsupported(operationName: "Watch", target: "Express backend")) {
            try TypeScriptBackendApiPackageGenerator(package: package).generatedFiles()
        }
    }

    @Test func `express backend validates event streams before generation`() {
        let package = package(watch: watch(events: []))
        #expect(throws: ApiEventStreamError.invalid(operationName: "Watch", violation: .noEvents)) {
            try TypeScriptBackendApiPackageGenerator(package: package).generatedFiles()
        }
    }
}
