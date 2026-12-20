import Foundation
import GeneratorModels
@testable import OpenApiYamlGenerator
import Testing

struct OpenApiYamlIdempotencyKeyTests {
    @Test func `idempotent operation documents its idempotency key header`() throws {
        let place = ApiOperation.post(name: "place", path: .relative("/orders"), security: .unsecured, request: nil)
        let package = ApiPackage(
            name: "Shop", targetDirUrl: URL(fileURLWithPath: "/unused"),
            modules: [ApiModule(name: "Shop", definitions: [ApiService(name: "Orders", operations: [place.idempotent()])])],
        )

        let yaml = try OpenApiYamlPackageGenerator(package: package).generatedFile().contents

        #expect(yaml.contains("""
                  name: "Idempotency-Key"
                  in: "header"
                  required: true
        """))
    }
}
