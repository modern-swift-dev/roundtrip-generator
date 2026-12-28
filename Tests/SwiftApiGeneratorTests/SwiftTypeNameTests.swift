import Foundation
import GeneratorModels
@testable import SwiftApiGenerator
import Testing

struct SwiftTypeNameTests {
    private let packageAddress = ApiTypeSchema.object("Address") { ApiModelProperty.string("package") }
    private let serviceAddress = ApiTypeSchema.object("Address") { ApiModelProperty.string("service") }

    @Test func `an operation uses the type it refers to when another level has one of the same name`() throws {
        let code = try generated(references: [packageAddress], service: ApiService(name: "Items", references: [serviceAddress]) {
            ApiOperation.get(name: "ofPackage", path: .relative("/package"), response: packageAddress.asRef)
            ApiOperation.get(name: "ofService", path: .relative("/service"), response: serviceAddress.asRef)
        })

        #expect(try #require(code["Shop/Items/ShopItems+OfPackageOperation.generated.swift"]).contains("typealias Response = PackageAddress\n"))
        #expect(try #require(code["Shop/Items/ShopItems+OfServiceOperation.generated.swift"]).contains("typealias Response = Address\n"))
        #expect(try #require(code["Shared/Address.generated.swift"]).contains("public typealias PackageAddress = Address\n"))
    }

    @Test func `a property uses the type of the contract next to an inline object of the same name`() throws {
        let event = ApiTypeSchema.object("Event") {
            ApiModelProperty.date("starts_at")
            ApiModelProperty(rawName: "day", propertyName: "day", dataType: .object("Date") { ApiModelProperty.int("weekday") })
        }
        let code = try generated(service: ApiService(name: "Items", references: [event]) {
            ApiOperation.get(name: "get", path: .relative("/event"), response: event.asRef)
        })

        let model = try #require(code["Shop/Items/Models/ShopItems+Event.generated.swift"])
        #expect(model.contains("public var startsAt: Foundation.Date\n"))
        #expect(model.contains("public var day: Date\n"))
    }

    @Test func `names that nothing hides are not qualified`() throws {
        let code = try generated(service: ApiService(name: "Items", references: [serviceAddress]) {
            ApiOperation.post(name: "save", path: .relative("/service"), request: serviceAddress.asRef, response: serviceAddress.asRef)
        })

        let everything = code.values.joined()
        #expect(!everything.contains("Swift."))
        #expect(!everything.contains("Foundation."))
        #expect(!everything.contains("typealias PackageAddress"))
        #expect(!everything.contains("CONTRACT_TYPE"))
    }

    @Test(arguments: ["JSONWireValue", "MessageChannel"])
    func `a model that would be declared twice is refused by name`(name: String) {
        let model = ApiTypeSchema.object(name) { ApiModelProperty.string("text") }
        let error = #expect(throws: ApiValidationError.self) {
            try generated(references: [model], service: ApiService(name: "Items") {
                ApiOperation.webSocket(
                    name: "join",
                    path: .relative("/channel"),
                    clientMessages: [ApiChannelMessage("say", model.asRef)],
                    serverMessages: [ApiChannelMessage("said", model.asRef)],
                )
            })
        }
        #expect(error.map(String.init(describing:))?.contains("would declare the type \(name) twice") == true)
    }

    @Test func `a model that hides a name without a qualified form is refused by name`() {
        let model = ApiTypeSchema.object("URLRequest") { ApiModelProperty.string("text") }
        let error = #expect(throws: ApiValidationError.self) {
            try generated(references: [model], service: ApiService(name: "Items") {
                ApiOperation.get(name: "get", path: .relative("/request"), response: model.asRef)
            })
        }
        #expect(error.map(String.init(describing:))?.contains("Rename the type URLRequest of the contract") == true)
    }

    @Test func `an initializer sets a property named self and its wire name stays`() throws {
        let links = ApiTypeSchema.object("Links") { ApiModelProperty.string("self") }
        let code = try generated(service: ApiService(name: "Items", references: [links]) {
            ApiOperation.get(name: "get", path: .relative("/{self}"), parameters: [.path("self", .string())], response: links.asRef)
        })

        let model = try #require(code["Shop/Items/Models/ShopItems+Links.generated.swift"])
        #expect(model.contains("public init(self self_: String) {\n            self.`self` = self_\n"))
        #expect(model.contains("case `self` = \"self\"\n"))
        #expect(try #require(code["Shop/Items/ShopItems+GetOperation.generated.swift"]).contains("of: \"{self}\""))
    }

    @Test func `no two files have the same name, which Swift does not compile`() throws {
        let streams = ApiTypeSchema.object("EventStreams") { ApiModelProperty.int("count") }
        let code = try generated(references: [streams], service: ApiService(name: "Items") {
            ApiOperation.get(name: "watch", path: .relative("/events"), events: .eventStream { ApiStreamEvent("changed", streams.asRef) })
        })

        let names = code.keys.map { ($0 as NSString).lastPathComponent }
        #expect(Set(names).count == names.count)
        #expect(names.contains("EventStreams+2.generated.swift"))
    }

    /// The names a client uses come from the generators, so the sample client with its many features must know them all.
    @Test func `every type that generated code uses is known`() throws {
        let root = (0 ..< 3).reduce(URL(fileURLWithPath: #filePath)) { url, _ in url.deletingLastPathComponent() }
        let directory = root.appendingPathComponent("samples/swift-client/src/generated")
        let paths = try FileManager.default.subpathsOfDirectory(atPath: directory.path).filter { $0.hasSuffix(".swift") }
        let files = try paths.map { path in
            try SwiftSourceFile(relativePath: path, contents: String(contentsOf: directory.appendingPathComponent(path), encoding: .utf8))
        }

        // Conditions such as `canImport(Combine)`, and the generic parameters of extended types.
        let others: Set = ["Combine", "Element", "Failure", "FoundationNetworking", "Key", "Value"]
        let unknown = try SwiftNameResolution.unknownNames(in: files, externalNames: .swiftClient).subtracting(others)
        #expect(unknown == [])
    }

    private func generated(references: [ApiTypeSchema] = [], service: ApiService) throws -> [String: String] {
        let package = ApiPackage(name: "Example", targetDirUrl: URL(fileURLWithPath: "/unused"), references: references) {
            ApiModule(name: "Shop") { service }
        }
        let files = try ApiPackageGenerator(package: package).generatedFiles()
        return Dictionary(uniqueKeysWithValues: files.map { ($0.relativePath, $0.contents) })
    }
}
