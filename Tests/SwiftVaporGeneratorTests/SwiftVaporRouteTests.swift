import Foundation
import GeneratorModels
import SwiftVaporGenerator
import Testing

struct SwiftVaporRouteTests {
    @Test func `only paths that Vapor's router cannot reach get an additional route`() throws {
        let service = ApiService(name: "Items", operations: [
            .get(name: "fixed", path: .relative("/a/c")),
            .get(name: "first", path: .relative("/a/{x}"), parameters: [.path("x", .string())]),
            // Behind `/a/{x}`, which matches everything that these match below `/a`.
            .get(name: "second", path: .relative("/{y}/b"), parameters: [.path("y", .string())]),
            .get(name: "deep", path: .relative("/{y}/c/{z}"), parameters: [.path("y", .string()), .path("z", .string())]),
            // Another method has routes of its own.
            .delete(name: "remove", path: .relative("/{y}/c/{z}"), parameters: [.path("y", .string()), .path("z", .string())])
        ])
        let package = ApiPackage(name: "Example", targetDirUrl: .temporaryDirectory, modules: [ApiModule(name: "Shop", definitions: [service])])
        let files = try SwiftVaporApiPackageGenerator(package: package).generatedFiles()
        let controller = try #require(files.first { $0.relativePath.hasSuffix("ShopItemsController.generated.swift") }).contents
        let routes = controller.split(separator: "\n").map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { $0.hasPrefix("routes.on") || $0.hasPrefix("req.parameters.set") }

        #expect(routes == [
            #"routes.on(.GET, .constant("a"), .constant("c"), use: fixed)"#,
            #"routes.on(.GET, .constant("a"), .parameter("x"), use: first)"#,
            #"routes.on(.GET, .parameter("y"), .constant("b"), use: second)"#,
            #"routes.on(.GET, .parameter("y"), .constant("c"), .parameter("z"), use: deep)"#,
            #"routes.on(.GET, .constant("a"), .constant("c"), .parameter("z")) { req in"#,
            #"req.parameters.set("y", to: "a")"#,
            #"routes.on(.DELETE, .parameter("y"), .constant("c"), .parameter("z"), use: remove)"#
        ])
    }
}
