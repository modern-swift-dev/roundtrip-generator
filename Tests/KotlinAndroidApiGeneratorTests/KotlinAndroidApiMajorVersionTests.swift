import Foundation
import GeneratorModels
@testable import KotlinAndroidApiGenerator
import Testing

struct KotlinAndroidApiMajorVersionTests {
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

    private func generated(_ package: ApiPackage) throws -> [KotlinAndroidGeneratedTextFile] {
        try KotlinAndroidApiPackageGenerator(package: package).generatedFiles()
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
