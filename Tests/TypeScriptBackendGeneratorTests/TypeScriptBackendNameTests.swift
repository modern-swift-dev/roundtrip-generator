import Foundation
import GeneratorModels
import Testing
import TypeScriptBackendGenerator

struct TypeScriptBackendNameTests {
    private let paged = ApiTypeSchema.object("PagedResults") { ApiModelProperty.string("title") }

    private func files(references: [ApiTypeSchema], _ operations: ApiOperation...) throws -> [TypeScriptBackendGeneratedTextFile] {
        let package = ApiPackage(name: "Names", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Shop", definitions: [ApiService(name: "Orders", operations: operations, references: references)])
        ])
        return try TypeScriptBackendApiPackageGenerator(package: package).generatedFiles()
    }

    @Test func `a model named PagedResults takes the place of the generated type`() throws {
        let models = try #require(files(references: [paged], .get(name: "get", path: .relative("/page"), response: paged.asRef))
            .first { $0.relativePath.hasSuffix("models.ts") }?.contents)

        #expect(models.contains("export interface PagedResults {"))
        #expect(!models.contains("PagedResults<T>"))
    }

    @Test func `a model named PagedResults is refused next to paged results`() {
        #expect(throws: TypeScriptBackendGeneratorError.invalidPackage(
            reason: "the contract declares a model named PagedResults and also has paged results; rename the model",
        )) {
            try files(references: [paged], .get(
                name: "list", path: .relative("/pages"), response: .genericReference(typeName: "PagedResults", genericTypes: [paged.asRef]),
            ))
        }
    }

    @Test func `the index exports a model instead of the type that an operation generates with its name`() throws {
        let input = ApiTypeSchema.object("ShopOrdersMoveInput") { ApiModelProperty.string("title") }
        let index = try #require(files(references: [input], .post(name: "move", path: .relative("/{id}"), parameters: [.path("id", .int64())], request: input.asRef))
            .first { $0.relativePath == "src/generated/index.ts" }?.contents)

        #expect(index.contains("export type {\n    ShopOrdersMoveInput\n} from \"./models.js\";"))
    }

    @Test func `the routes import and declare only what they use`() throws {
        let routes = try #require(files(references: [], .get(name: "ping", path: .relative("/ping")))
            .first { $0.relativePath.hasSuffix("routes.ts") }?.contents)

        #expect(routes.contains("import type {\n    GeneratedBodyLimits,\n    GeneratedResponse\n} from \"./runtime.js\";"))
        #expect(!routes.contains("parseJsonBody"))
        #expect(!routes.contains("function generatedRequiredMultipartPart"))
        #expect(!routes.contains("./models.js"))
    }

    @Test func `an enum parameter with an external type needs an input binding`() throws {
        let routes = try #require(files(references: [], .get(
            name: "list", path: .relative("/orders"), parameters: [.query("status", .stringEnumValue(type: .reference(typeName: "ExternalStatus", strict: false))).optional],
        )).first { $0.relativePath.hasSuffix("routes.ts") }?.contents)

        #expect(routes.contains("status?: unknown | undefined;"))
        #expect(routes.contains(#"if (!bindings?.shopOrdersList?.input) { throw new Error("Missing schema binding for shopOrdersList input"); }"#))
    }
}
