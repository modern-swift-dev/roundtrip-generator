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
        #expect(contents.contains("export interface V1CatalogItem {\n    name: string;"))
        #expect(contents.contains("export interface V2CatalogItem {\n    title: string;"))
    }

    @Test func `only types whose names clash get the names of their module and service`() throws {
        func type(_ name: String, _ property: String) -> ApiTypeSchema {
            .object(typeName: name, properties: [.string(property), .stringEnum("status", values: [property])])
        }
        let shared = ApiTypeSchema.object(typeName: "Tag", properties: [.string("label")])
        let packageItem = ApiTypeSchema.object(typeName: "Item", properties: [.string("packageItem")])
        let items = type("Item", "catalogItem"), stores = type("Item", "storeItem"), posts = type("Item", "blogItem")
        func list(_ name: String, _ type: ApiTypeSchema) -> ApiOperation {
            .get(name: name, path: .relative("/\(name)"), security: .unsecured, response: .array(type.asRef))
        }
        let package = ApiPackage(name: "Shop", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Catalog", definitions: [
                ApiService(name: "Items", operations: [list("items", items)], references: [items]),
                ApiService(name: "Stores", operations: [list("stores", stores), list("tags", shared)], references: [stores])
            ]),
            ApiModule(name: "Blog", definitions: [
                ApiService(name: "Posts", operations: [list("posts", posts), list("all", packageItem)])
            ], references: [posts])
        ], references: [packageItem, shared])
        let files = try TypeScriptBackendApiPackageGenerator(package: package).generatedFiles()
        let models = try #require(files.first { $0.relativePath.hasSuffix("models.ts") }?.contents)
        let routes = try #require(files.first { $0.relativePath.hasSuffix("routes.ts") }?.contents)

        #expect(models.matches(of: #/export interface (\w+) \{/#).map { String($0.output.1) } == ["Item", "Tag", "CatalogItemsItem", "CatalogStoresItem", "BlogItem"])
        #expect(models.matches(of: #/export type (\w+) = /#).map { String($0.output.1) } == ["CatalogItemsStatus", "CatalogStoresStatus", "BlogStatus"])
        #expect(routes.contains("Models.CatalogStoresItem[]"))
        #expect(routes.contains("Models.Tag[]"))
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
                        ApiOperation.get(name: "list", path: .relative("/items"), security: .unsecured, response: .array(item.asRef)).versioned(.v1),
                        ApiOperation.get(name: "search", path: .relative("/items"), security: .unsecured, response: .array(itemV2.asRef)).versioned(.v2)
                    ], references: [item, itemV2])
                ])
            ],
        )
    }
}
