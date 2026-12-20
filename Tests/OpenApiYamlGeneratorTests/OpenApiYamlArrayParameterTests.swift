import Foundation
import GeneratorModels
@testable import OpenApiYamlGenerator
import Testing

/// Every generated client sends an array parameter as one comma-separated value
/// (`?status=active,paused`), and every generated server reads it that way.
struct OpenApiYamlArrayParameterTests {
    @Test func `array query parameter is documented as one comma-separated value`() throws {
        let yaml = try openApi(parameter: .query("status", .stringArray()))

        #expect(yaml.contains("""
                  name: "status"
                  in: "query"
                  required: true
                  style: "form"
                  explode: false
        """))
    }

    @Test func `array cookie parameter is documented as one comma-separated value`() throws {
        let yaml = try openApi(parameter: .cookie("ids", .intArray()))

        #expect(yaml.contains("""
                  name: "ids"
                  in: "cookie"
                  required: true
                  style: "form"
                  explode: false
        """))
    }

    @Test func `single-value query parameter keeps the default style`() throws {
        let yaml = try openApi(parameter: .query("limit", .int()))

        #expect(!yaml.contains("explode"))
    }

    private func openApi(parameter: ApiParameter) throws -> String {
        let list = ApiOperation.get(
            name: "list", path: .relative("/projects"), security: .unsecured,
            parameters: [parameter], response: nil,
        )
        let package = ApiPackage(
            name: "Shop", targetDirUrl: URL(fileURLWithPath: "/unused"),
            modules: [ApiModule(name: "Shop", definitions: [ApiService(name: "Projects", operations: [list])])],
        )
        return try OpenApiYamlPackageGenerator(package: package).generatedFile().contents
    }
}
