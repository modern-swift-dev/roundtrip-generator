import Foundation
import GeneratorModels
@testable import KotlinSpringBootGenerator
import Testing

struct KotlinSpringBootMajorTests {
    @Test func `one application serves every major under its own path prefix`() throws {
        let files = try KotlinSpringBootApiPackageGenerator(package: package).generatedFiles()
        func file(endingWith suffix: String) throws -> String {
            try #require(files.first { $0.relativePath.hasSuffix(suffix) }?.contents)
        }

        #expect(try file(endingWith: "/MetaInfoController.kt").contains(#""/api/meta""#))
        #expect(try file(endingWith: "/v1catalog/items/V1CatalogItemsController.kt").contains(#""/api/v1/items/{id}""#))
        #expect(try file(endingWith: "/v2catalog/items/V2CatalogItemsController.kt").contains(#""/api/v2/items/{id}""#))
        #expect(try file(endingWith: "/v1catalog/items/models/Item.kt").contains("val name: String"))
        #expect(try file(endingWith: "/v2catalog/items/models/Item.kt").contains("val title: String"))
    }

    @Test func `a server takes another path prefix from a contract resolved beforehand`() throws {
        let files = try KotlinSpringBootApiPackageGenerator(package: package.allMajors(pathPrefix: "/shop")).generatedFiles()
        let controller = try #require(files.first { $0.relativePath.hasSuffix("/V2CatalogItemsController.kt") }?.contents)

        #expect(controller.contains(#""/shop/v2/items/{id}""#))
    }

    private var package: ApiPackage {
        let item = ApiTypeSchema.object(typeName: "Item", properties: [.string("name")])
        let itemV2 = ApiTypeSchema.object(typeName: "Item", properties: [.string("title")])
        return ApiPackage(
            name: "Shop",
            targetDirUrl: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true),
            modules: [
                ApiModule(name: "Meta", definitions: [
                    ApiService(name: "Info", operations: [.get(name: "meta", path: .relative("/api/meta"), security: .unsecured)])
                ]),
                ApiModule(name: "Catalog", definitions: [
                    ApiService(name: "Items", operations: [
                        ApiOperation.get(name: "get", path: .relative("/items/{id}"), security: .unsecured, parameters: [.path("id", .string())], response: item.asRef).versioned(.v1),
                        ApiOperation.get(name: "get", path: .relative("/items/{id}"), security: .unsecured, parameters: [.path("id", .string())], response: itemV2.asRef).versioned(.v2)
                    ], references: [item, itemV2])
                ])
            ],
        )
    }
}
