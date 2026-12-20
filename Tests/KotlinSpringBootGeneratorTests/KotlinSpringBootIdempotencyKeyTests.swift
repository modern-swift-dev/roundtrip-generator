import Foundation
import GeneratorModels
@testable import KotlinSpringBootGenerator
import Testing

struct KotlinSpringBootIdempotencyKeyTests {
    @Test func `required key is a typed service input that spring refuses when missing`() throws {
        let controller = try generatedFile(endingWith: "/ShopOrdersController.kt", key: .required)
        let request = try generatedFile(endingWith: "/ShopOrdersPlaceRequest.kt", key: .required)

        // A required @RequestHeader makes Spring answer 400 before the controller method runs.
        #expect(controller.contains(#"@RequestHeader("Idempotency-Key") idempotencyKey: String,"#))
        #expect(request.contains("val idempotencyKey: String,"))
    }

    @Test func `optional key is nullable`() throws {
        let controller = try generatedFile(endingWith: "/ShopOrdersController.kt", key: .optional)

        #expect(controller.contains(#"@RequestHeader("Idempotency-Key", required = false) idempotencyKey: String? = null,"#))
    }

    private func generatedFile(endingWith suffix: String, key: ApiIdempotencyKeyRequirement) throws -> String {
        let package = ApiPackage(
            name: "Shop",
            targetDirUrl: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true),
            modules: [
                ApiModule(name: "Shop", definitions: [
                    ApiService(name: "Orders", operations: [
                        ApiOperation.post(name: "place", path: .relative("/orders"), security: .unsecured, request: nil).idempotent(key)
                    ])
                ])
            ],
        )
        let files = try KotlinSpringBootApiPackageGenerator(package: package).generatedFiles()
        return try #require(files.first { $0.relativePath.hasSuffix(suffix) }?.contents)
    }
}
