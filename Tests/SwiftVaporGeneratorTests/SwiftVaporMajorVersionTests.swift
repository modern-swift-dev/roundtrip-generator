import Foundation
import GeneratorModels
@testable import SwiftVaporGenerator
import Testing

struct SwiftVaporMajorVersionTests {
    @Test func `one server serves every major under its own path prefix`() throws {
        let files = try SwiftVaporApiPackageGenerator(package: package).generatedFiles()
        let contents = files.map(\.contents).joined(separator: "\n")

        #expect(contents.contains(#"routes.on(.GET, .constant("api"), .constant("v1"), .constant("items"), use: list)"#))
        #expect(contents.contains(#"routes.on(.GET, .constant("api"), .constant("v2"), .constant("items"), use: search)"#))
        #expect(contents.contains(#"routes.on(.GET, .constant("api"), .constant("meta"), use: meta)"#))
        // A type both majors use is generated once, under a name that outlives either major.
        #expect(files.contains { $0.relativePath.hasSuffix("/Models/Category.generated.swift") })
    }

    private var package: ApiPackage {
        let item = ApiTypeSchema.object(typeName: "Item", properties: [.string("name")])
        let itemV2 = ApiTypeSchema.object(typeName: "ItemV2", properties: [.string("title")])
        let category = ApiTypeSchema.object(typeName: "Category", properties: [.string("name")])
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
                        ApiOperation.get(name: "search", path: .relative("/items"), security: .unsecured, response: .array(itemV2.asRef)).versioned(.v2),
                        ApiOperation.get(name: "categories", path: .relative("/categories"), security: .unsecured, response: .array(category.asRef)).versioned(.v1, .v2)
                    ], references: [item, itemV2])
                ], references: [category])
            ],
        )
    }
}
