import Foundation
import GeneratorModels
import Testing
@testable import TypeScriptApiGenerator

struct TypeScriptApiMajorTests {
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
        let files = try TypeScriptApiPackageGenerator(
            package: package.major(.v1),
            options: .existingProject(sourceDirectory: "src/generated-v1", runtimeModule: "../generated/runtime.js"),
        ).generatedFiles()
        let contents = { (name: String) in files.first { $0.relativePath == "src/generated-v1/\(name)" }?.contents ?? "" }

        #expect(!files.contains { $0.relativePath.hasSuffix("runtime.ts") })
        #expect(contents("operations.ts").contains("} from \"../generated/runtime.js\";"))
        #expect(contents("models.ts").contains("import * as runtime from \"../generated/runtime.js\";"))
        #expect(contents("index.ts").contains("export * from \"../generated/runtime.js\";"))
        #expect(!files.map(\.contents).joined().contains("\"./runtime.js\""))
    }

    @Test func `a client cannot generate a runtime it takes from another module`() {
        let options = TypeScriptGeneratorOptions(runtimeModule: "../generated/runtime.js", layout: .existingProject)

        #expect(throws: TypeScriptGeneratorError.runtimeOutsideSourceDirectory(runtimeModule: "../generated/runtime.js")) {
            try TypeScriptApiPackageGenerator(package: package.major(.v1), options: options).generatedFiles()
        }
    }

    @Test func `a standalone package compiles every source under src`() throws {
        let files = try generated(package.major(.v2))
        let tsconfig = try #require(files.first { $0.relativePath == "tsconfig.json" })

        #expect(tsconfig.contents.contains(#""include": ["src/**/*.ts"]"#))
    }

    private func generated(_ package: ApiPackage) throws -> [TypeScriptGeneratedTextFile] {
        try TypeScriptApiPackageGenerator(package: package).generatedFiles()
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
