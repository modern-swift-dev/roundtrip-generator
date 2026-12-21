import Foundation
import GeneratorBuilder
import GeneratorModels
@testable import SwiftApiGenerator
import Testing

struct SwiftImportsDXTests {
    @Test func `adds runtime imports and preserves explicit annotations`() {
        let package = ApiPackage(
            name: "Example", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [],
            referencedModules: [], references: [], commonReferences: [],
            imports: [.init(name: "RoundTrip", annotation: "@preconcurrency"), "Custom", "Custom"],
        )
        #expect(package.swiftImports.map(\.name) == ["Custom", "Foundation", "FoundationNetworking", "RoundTrip", "RoundTripREST"])
        #expect(package.swiftImports.first { $0.name == "RoundTrip" }?.annotation == "@preconcurrency")
    }

    @Test func `automatic imports never duplicate annotated imports`() {
        let imports: [ApiImport] = ["Foundation", .init(name: "Foundation", annotation: "@preconcurrency"), "Foundation"]
        #expect(imports.swiftUniqueImports == [.init(name: "Foundation", annotation: "@preconcurrency")])
        let operation = ApiOperation.get(name: "list", path: .relative("/users"), response: .string())
        let code = ApiOperationGenerator(operation: operation).swiftCode(parentClassName: "Users", imports: imports).toString()
        #expect(code.components(separatedBy: "import Foundation").count == 2)
        #expect(code.contains("@preconcurrency import Foundation"))
    }

    @Test func `imports modules that exist on some platforms only behind can import`() {
        #expect(SwiftImport(name: "FoundationNetworking").toString() == """
        #if canImport(FoundationNetworking)
            import FoundationNetworking
        #endif

        """)
        #expect(SwiftImport(name: "Combine", annotation: "preconcurrency").toString() == """
        #if canImport(Combine)
            @preconcurrency import Combine
        #endif

        """)
        #expect(SwiftImport(name: "Foundation").toString() == "import Foundation")
    }
}
