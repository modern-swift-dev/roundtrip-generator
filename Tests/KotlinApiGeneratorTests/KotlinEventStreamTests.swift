import Foundation
import GeneratorModels
import KotlinApiGenerator
import Testing

struct KotlinEventStreamTests {
    private func watch(events: [ApiStreamEvent]) -> ApiOperation {
        ApiOperation.get(name: "watch", path: .relative("/watch"), security: .unsecured, events: .eventStream(events: events))
    }

    private func package(watch: ApiOperation) -> ApiPackage {
        let status = ApiOperation.get(name: "status", path: .relative("/status"), security: .unsecured)
        return ApiPackage(name: "Streams", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Live", definitions: [ApiService(name: "Feed", operations: [status, watch])])
        ])
    }

    @Test func `kotlin multiplatform client rejects event streams as unsupported`() {
        let package = package(watch: watch(events: [ApiStreamEvent("heartbeat")]))
        #expect(throws: ApiEventStreamError.unsupported(operationName: "Watch", target: "Kotlin Multiplatform client")) {
            try KotlinApiPackageGenerator(package: package).generatedFiles()
        }
    }

    @Test func `kotlin multiplatform client validates event streams before generation`() {
        let package = package(watch: watch(events: []))
        #expect(throws: ApiEventStreamError.invalid(operationName: "Watch", violation: .noEvents)) {
            try KotlinApiPackageGenerator(package: package).generatedFiles()
        }
    }

    @Test func `kotlin multiplatform client ignores backend only event streams`() {
        let package = package(watch: watch(events: [ApiStreamEvent("heartbeat")]).backendOnly())
        #expect(throws: Never.self) {
            try KotlinApiPackageGenerator(package: package).generatedFiles()
        }
    }
}
