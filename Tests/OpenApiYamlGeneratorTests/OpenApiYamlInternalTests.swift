import Foundation
import GeneratorModels
@testable import OpenApiYamlGenerator
import Testing

struct OpenApiYamlInternalTests {
    @Test func `an internal operation and the schema only it uses are left out`() throws {
        let probe = ApiTypeSchema.object(typeName: "ProbeResult", properties: [.string("value")])
        let item = ApiTypeSchema.object(typeName: "Item", properties: [.string("name")])
        let package = package(modules: [
            ApiModule(name: "Catalog", definitions: [
                ApiService(name: "Items", operations: [
                    .get(name: "list", path: .relative("/items"), security: .unsecured, response: .array(item.asRef)),
                    ApiOperation.get(name: "probe", path: .relative("/probe"), security: .unsecured, response: probe.asRef).internal()
                ], references: [item, probe])
            ])
        ])

        let yaml = try generated(package)

        #expect(yaml.contains("\"/items\":"))
        #expect(yaml.contains("\"Item\":"))
        #expect(!yaml.contains("/probe"))
        #expect(!yaml.contains("ProbeResult"))
    }

    @Test func `a schema used by public and internal operations stays`() throws {
        let item = ApiTypeSchema.object(typeName: "Item", properties: [.string("name")])
        let draft = ApiTypeSchema.object(typeName: "Draft", properties: [.ref("item", of: item)])
        let package = package(modules: [
            ApiModule(name: "Catalog", definitions: [
                ApiService(name: "Items", operations: [
                    .get(name: "read", path: .relative("/items/{id}"), security: .unsecured, parameters: [.path("id", .string(""))], response: item.asRef),
                    ApiOperation.get(name: "draft", path: .relative("/drafts"), security: .unsecured, response: draft.asRef).internal()
                ])
            ])
        ], references: [item, draft])

        let yaml = try generated(package)

        #expect(yaml.contains("\"Item\":"))
        #expect(!yaml.contains("Draft"))
        #expect(!yaml.contains("/drafts"))
    }

    @Test func `an internal module is left out with every schema it declares`() throws {
        let item = ApiTypeSchema.object(typeName: "Item", properties: [.string("name")])
        let probe = ApiTypeSchema.object(typeName: "ProbeResult", properties: [.string("value")])
        let fixture = ApiTypeSchema.object(typeName: "TestFixture", properties: [.string("seed")])
        let package = package(modules: [
            ApiModule(name: "Catalog", definitions: [
                ApiService(name: "Items", operations: [
                    .get(name: "list", path: .relative("/items"), security: .unsecured, response: .array(item.asRef))
                ], references: [item])
            ]),
            ApiModule(name: "Probes", definitions: [
                ApiService(name: "Health", operations: [
                    .get(name: "probe", path: .relative("/probe"), security: .unsecured, response: probe.asRef)
                ], references: [probe])
            ], references: [fixture]).internal()
        ])

        let yaml = try generated(package)

        #expect(yaml.contains("\"/items\":"))
        #expect(!yaml.contains("/probe"))
        #expect(!yaml.contains("ProbeResult"))
        #expect(!yaml.contains("TestFixture"))
    }

    @Test func `an internal module stays internal in one major's document`() throws {
        let item = ApiTypeSchema.object(typeName: "Item", properties: [.string("name")])
        let fixture = ApiTypeSchema.object(typeName: "TestFixture", properties: [.string("seed")])
        let package = package(modules: [
            ApiModule(name: "Catalog", definitions: [
                ApiService(name: "Items", operations: [
                    ApiOperation.get(name: "list", path: .relative("/items"), security: .unsecured, response: .array(item.asRef)).versioned(.v1),
                    ApiOperation.get(name: "search", path: .relative("/items"), security: .unsecured, response: .array(item.asRef)).versioned(.v2)
                ], references: [item])
            ]),
            ApiModule(name: "Probes", definitions: [
                ApiService(name: "Health", operations: [
                    ApiOperation.get(name: "probe", path: .relative("/probe"), security: .unsecured).versioned(.v2)
                ])
            ], references: [fixture]).internal()
        ])

        let yaml = try generated(package.major(.v1))

        #expect(yaml.contains("\"/api/v1/items\":"))
        #expect(!yaml.contains("TestFixture"))
    }

    @Test func `a public operation referring to a type of an internal module is refused`() {
        let probe = ApiTypeSchema.object(typeName: "ProbeResult", properties: [.string("value")])
        let wrapper = ApiTypeSchema.object(typeName: "Status", properties: [.ref("probe", of: probe)])
        let package = package(modules: [
            ApiModule(name: "Catalog", definitions: [
                ApiService(name: "Items", operations: [
                    .get(name: "status", path: .relative("/status"), security: .unsecured, response: wrapper.asRef)
                ], references: [wrapper])
            ]),
            ApiModule(name: "Probes", definitions: [], references: [probe]).internal()
        ])

        let error = #expect(throws: ApiValidationError.self) {
            try generated(package)
        }

        #expect(error?.localizedDescription == "Public operation Catalog.Items.Status refers to ProbeResult, defined in internal module Probes")
    }

    @Test func `a public operation naming a type of an internal module without its schema is refused`() {
        let probe = ApiTypeSchema.object(typeName: "ProbeResult", properties: [.string("value")])
        let package = package(modules: [
            ApiModule(name: "Catalog", definitions: [
                ApiService(name: "Items", operations: [
                    .get(name: "status", path: .relative("/status"), security: .unsecured, response: .array(.reference(typeName: "ProbeResult")))
                ])
            ]),
            ApiModule(name: "Probes", definitions: [], references: [probe]).internal()
        ])

        let error = #expect(throws: ApiValidationError.self) {
            try generated(package)
        }

        #expect(error?.localizedDescription == "Public operation Catalog.Items.Status refers to ProbeResult, defined in internal module Probes")
    }

    @Test func `a public type referring to a type of an internal module is refused`() {
        let probe = ApiTypeSchema.object(typeName: "ProbeResult", properties: [.string("value")])
        let wrapper = ApiTypeSchema.object(typeName: "Status", properties: [.ref("probe", of: probe)])
        let package = package(modules: [
            ApiModule(name: "Probes", definitions: [], references: [probe]).internal()
        ], references: [wrapper])

        let error = #expect(throws: ApiValidationError.self) {
            try generated(package)
        }

        #expect(error?.localizedDescription == "Public type Status refers to ProbeResult, defined in internal module Probes")
    }

    @Test func `a referenced module's operation referring to a type of an internal module is refused`() {
        let probe = ApiTypeSchema.object(typeName: "ProbeResult", properties: [.string("value")])
        let package = ApiPackage(
            name: "Shop",
            targetDirUrl: URL(fileURLWithPath: "/unused"),
            modules: [ApiModule(name: "Probes", definitions: [], references: [probe]).internal()],
            referencedModules: [ApiModule(name: "Shared", definitions: [
                ApiService(name: "Status", operations: [.get(name: "status", path: .relative("/status"), security: .unsecured, response: probe.asRef)])
            ])],
        )

        let error = #expect(throws: ApiValidationError.self) {
            try generated(package)
        }

        #expect(error?.localizedDescription == "Public operation Shared.Status.Status refers to ProbeResult, defined in internal module Probes")
    }

    @Test func `a public type only internal operations use may refer to a type of an internal module`() throws {
        let probe = ApiTypeSchema.object(typeName: "ProbeResult", properties: [.string("value")])
        let wrapper = ApiTypeSchema.object(typeName: "Status", properties: [.ref("probe", of: probe)])
        let package = package(modules: [
            ApiModule(name: "Catalog", definitions: [
                ApiService(name: "Items", operations: [
                    .get(name: "list", path: .relative("/items"), security: .unsecured),
                    ApiOperation.get(name: "status", path: .relative("/status"), security: .unsecured, response: wrapper.asRef).internal()
                ], references: [wrapper])
            ]),
            ApiModule(name: "Probes", definitions: [], references: [probe]).internal()
        ])

        let yaml = try generated(package)

        #expect(!yaml.contains("Status"))
        #expect(!yaml.contains("ProbeResult"))
    }

    private func generated(_ package: ApiPackage) throws -> String {
        try OpenApiYamlPackageGenerator(package: package).generatedFile().contents
    }

    private func package(modules: [ApiModule], references: [ApiTypeSchema] = []) -> ApiPackage {
        ApiPackage(name: "Shop", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: modules, references: references)
    }
}
