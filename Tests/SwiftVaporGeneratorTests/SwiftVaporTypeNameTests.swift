import Foundation
import GeneratorModels
import SwiftApiGenerator
@testable import SwiftVaporGenerator
import Testing

struct SwiftVaporTypeNameTests {
    @Test func `the server uses its own types next to models of the same name`() throws {
        let request = ApiTypeSchema.object("Request") { ApiModelProperty.date("created_at") }
        let date = ApiTypeSchema.object("Date") { ApiModelProperty.int("year") }
        let code = try generated(references: [request, date], options: .init())

        let model = try #require(code["Sources/App/Generated/Models/Request.generated.swift"])
        #expect(model.contains("public struct Request: "))
        #expect(model.contains("public var createdAt: Foundation.Date\n"))
        let controller = try #require(code["Sources/App/Generated/Controllers/ShopItemsController.generated.swift"])
        #expect(controller.contains("func post(req: Vapor.Request) async throws -> Response"))
        #expect(controller.contains("GeneratedBodyReader.json(Request.self"))
    }

    @Test func `the run target uses Vapor next to a model named Application`() throws {
        let application = ApiTypeSchema.object("Application") { ApiModelProperty.string("name") }
        let code = try generated(references: [application], options: .init())

        #expect(try #require(code["Sources/Run/main.swift"]).contains("try await Vapor.Application.make(env)"))
        #expect(try #require(code["Sources/App/configure.swift"]).contains("_ app: Vapor.Application,"))
    }

    @Test(arguments: ["PagedResults", "StreamMessage", "Time"])
    func `a model named like a type of the runtime is refused by name`(name: String) {
        let model = ApiTypeSchema.object(name) { ApiModelProperty.string("text") }
        let error = #expect(throws: ApiValidationError.self) {
            try generated(references: [model], options: .init())
        }
        #expect(error.map(String.init(describing:))?.contains("would declare the type \(name) twice") == true)
    }

    /// The names a server uses come from the generators, so the sample server with its many features must know them all.
    @Test func `every type that generated code uses is known`() throws {
        let root = (0 ..< 3).reduce(URL(fileURLWithPath: #filePath)) { url, _ in url.deletingLastPathComponent() }
        let directory = root.appendingPathComponent("samples/swift-vapor/Sources")
        let paths = try FileManager.default.subpathsOfDirectory(atPath: directory.path).filter { $0.hasSuffix(".swift") }
        let files = try paths.map { path in
            try SwiftSourceFile(relativePath: path, contents: String(contentsOf: directory.appendingPathComponent(path), encoding: .utf8))
        }

        // The generic parameters of extended types.
        let others: Set = ["Event", "Key", "Value"]
        let unknown = try SwiftNameResolution.unknownNames(in: files, externalNames: .swiftVapor).subtracting(others)
        #expect(unknown == [])
    }

    private func generated(references: [ApiTypeSchema], options: SwiftVaporGeneratorOptions) throws -> [String: String] {
        let package = ApiPackage(name: "Example", targetDirUrl: URL(fileURLWithPath: "/unused"), references: references) {
            ApiModule(name: "Shop") {
                ApiService(name: "Items") {
                    ApiOperation.post(name: "post", path: .relative("/items"), request: references[0].asRef)
                }
            }
        }
        let files = try SwiftVaporApiPackageGenerator(package: package, options: options).generatedFiles()
        return Dictionary(uniqueKeysWithValues: files.map { ($0.relativePath, $0.contents) })
    }
}
