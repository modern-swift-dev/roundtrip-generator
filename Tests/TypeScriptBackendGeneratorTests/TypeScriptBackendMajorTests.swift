import Foundation
import GeneratorModels
import Testing
@testable import TypeScriptBackendGenerator

struct TypeScriptBackendMajorTests {
    @Test func `one server serves every major under its own path prefix`() throws {
        let contents = try TypeScriptBackendApiPackageGenerator(package: package).generatedFiles().map(\.contents).joined(separator: "\n")

        #expect(contents.contains(#"router.get("/api/v1/items""#))
        #expect(contents.contains(#"router.get("/api/v2/items""#))
        #expect(contents.contains(#"router.get("/api/meta""#))
    }

    private var package: ApiPackage {
        let item = ApiTypeSchema.object(typeName: "Item", properties: [.string("name")])
        let itemV2 = ApiTypeSchema.object(typeName: "ItemV2", properties: [.string("title")])
        return ApiPackage(
            name: "Shop",
            targetDirUrl: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true),
            modules: [
                ApiModule(name: "Meta", definitions: [
                    ApiService(name: "Info", operations: [.get(name: "meta", path: .relative("/api/meta"), security: .unsecured)])
                ]),
                ApiModule(name: "Catalog", definitions: [
                    ApiService(name: "Items", operations: [
                        ApiOperation.get(name: "list", path: .relative("/items"), security: .unsecured, response: .array(item.asRef)).versioned(.v1),
                        ApiOperation.get(name: "search", path: .relative("/items"), security: .unsecured, response: .array(itemV2.asRef)).versioned(.v2)
                    ], references: [item, itemV2])
                ])
            ],
        )
    }
}
