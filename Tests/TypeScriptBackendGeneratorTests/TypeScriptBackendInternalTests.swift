import Foundation
import GeneratorModels
import Testing
@testable import TypeScriptBackendGenerator

struct TypeScriptBackendInternalTests {
    @Test func `internal operations and modules are served`() throws {
        let probe = ApiTypeSchema.object(typeName: "ProbeResult", properties: [.string("value")])
        let package = ApiPackage(
            name: "Shop",
            targetDirUrl: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true),
            modules: [
                ApiModule(name: "Catalog", definitions: [
                    ApiService(name: "Items", operations: [
                        ApiOperation.get(name: "list", path: .relative("/items"), security: .unsecured).versioned(.v1),
                        ApiOperation.get(name: "clientOnly", path: .relative("/client-only"), security: .unsecured, response: probe.asRef).internal()
                    ], references: [probe])
                ]),
                ApiModule(name: "Probes", definitions: [
                    ApiService(name: "Health", operations: [.get(name: "probe", path: .relative("/probe"), security: .unsecured)])
                ]).internal()
            ],
        )

        let contents = try TypeScriptBackendApiPackageGenerator(package: package).generatedFiles().map(\.contents).joined(separator: "\n")

        #expect(contents.contains(#"router.get("/api/v1/items""#))
        #expect(contents.contains(#"router.get("/client-only""#))
        #expect(contents.contains(#"router.get("/probe""#))
        #expect(contents.contains("ProbeResult"))
    }
}
