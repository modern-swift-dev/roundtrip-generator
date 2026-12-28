import Foundation
import GeneratorModels
@testable import KotlinAndroidApiGenerator
import Testing

struct KotlinAndroidApiMajorTests {
    @Test func `a client is generated for one major`() throws {
        let contents = try generated(package.major(.v2)).map(\.contents).joined(separator: "\n")

        #expect(contents.contains("api/v2/items"))
        #expect(contents.contains("api/meta"))
        #expect(!contents.contains("api/v1/"))
    }

    @Test func `a contract with pending majors is refused`() {
        #expect(throws: ApiValidationError.self) {
            try generated(package)
        }
    }

    @Test func `a major's client uses the runtime of another major's client`() throws {
        let files = try KotlinAndroidApiPackageGenerator(
            package: package.major(.v1),
            options: .existingProject(basePackage: "com.example.apiv1", runtimePackage: "com.example.api"),
        ).generatedFiles()
        let operations = try #require(files.first { $0.relativePath.hasSuffix("/apiv1/catalog/items/CatalogItemsApi.kt") })
        let modules = try #require(files.first { $0.relativePath.hasSuffix("/apiv1/ApiModules.kt") })
        let item = try #require(files.first { $0.relativePath.hasSuffix("/Item.kt") })

        #expect(!files.contains { $0.relativePath.hasSuffix("ApiRuntime.kt") })
        #expect(operations.contents.contains("import com.example.api.RestClient"))
        #expect(!operations.contents.contains("import com.example.apiv1.RestClient"))
        #expect(modules.contents.contains("import com.example.api.ApiError"))
        #expect(item.contents.contains("import com.example.api.StrictLongSerializer"))
    }

    @Test func `a client cannot generate a runtime it takes from another package`() {
        let options = KotlinAndroidGeneratorOptions(basePackage: "com.example.apiv1", runtimePackage: "com.example.api", layout: .existingProject)

        #expect(throws: KotlinAndroidGeneratorError.runtimeOutsideBasePackage(runtimePackage: "com.example.api")) {
            try KotlinAndroidApiPackageGenerator(package: package.major(.v1), options: options).generatedFiles()
        }
    }

    private func generated(_ package: ApiPackage) throws -> [KotlinAndroidGeneratedTextFile] {
        try KotlinAndroidApiPackageGenerator(package: package).generatedFiles()
    }

    private var package: ApiPackage {
        let item = ApiTypeSchema.object(typeName: "Item", properties: [.string("name"), .int("stock")])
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
