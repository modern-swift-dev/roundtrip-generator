import Foundation
import GeneratorModels
import Testing

struct ApiMajorTests {
    private let item = ApiTypeSchema.object(typeName: "Item", properties: [.string("name")])
    private let itemV2 = ApiTypeSchema.object(typeName: "Item", properties: [.string("title")])
    private let category = ApiTypeSchema.object(typeName: "Category", properties: [.string("name")])
    private let meta = ApiTypeSchema.object(typeName: "Meta", properties: [.string("majors")])

    private var package: ApiPackage {
        let getItemV1 = ApiOperation.get(name: "get", path: .relative("/items/{id}"), security: .unsecured, response: item.asRef).versioned(.v1)
        let getItemV2 = ApiOperation.get(name: "get", path: .relative("/items/{id}"), security: .unsecured, response: itemV2.asRef).versioned(.v2)
        let categories = ApiOperation.get(name: "categories", path: .relative("/categories"), security: .unsecured, response: .array(category.asRef)).versioned(.v1, .v2)
        let getMeta = ApiOperation.get(name: "meta", path: .relative("/api/meta"), security: .unsecured, response: meta.asRef)
        return ApiPackage(name: "Api", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Meta", definitions: [ApiService(name: "Info", operations: [getMeta], references: [meta])]),
            ApiModule(name: "Catalog", definitions: [
                ApiService(name: "Items", operations: [getItemV1, getItemV2, categories], references: [item, itemV2])
            ], references: [category])
        ])
    }

    @Test func `copies keep the majors an operation belongs to`() {
        let operation = ApiOperation.get(name: "get", path: .relative("/items"), security: .unsecured).versioned(.v1, .v2)
        let copies = [
            operation.adding([]), operation.adaptingRequest { $0 }, operation.adaptingResponse { $0 },
            operation.renaming(to: "other"), operation.withExtraImports([]),
            operation.withSuccessResponse(status: 200, response: .none), operation.withRepeatedMultipartParts([]),
            operation.withOptionalMultipartParts([]), operation.withTextMultipartParts([]),
            operation.withMaxMultipartParts([:]), operation.withClientOnlyAcceptableStatuses([201]),
            operation.idempotent(), operation.backendOnly()
        ]
        #expect(copies.allSatisfy { $0.majors == [.v1, .v2] })
        #expect(ApiOperation.get(name: "meta", path: .relative("/meta"), security: .unsecured).majors.isEmpty)
    }

    @Test func `one major keeps its operations under its path prefix next to unversioned ones`() throws {
        let v1 = package.major(.v1)

        #expect(v1.modules.map(\.name) == ["Meta", "Catalog"])
        let operations = v1.modules.flatMap(\.definitions).flatMap(\.operations)
        #expect(operations.map(\.name) == ["Meta", "Get", "Categories"])
        #expect(operations.map(\.relativePath) == ["/api/meta", "/api/v1/items/{id}", "/api/v1/categories"])
        let unversioned = operations.allSatisfy(\.majors.isEmpty)
        #expect(unversioned)
        #expect(operations[1].response.dataType?.referenceUUID == item.uuid)
        try v1.requireResolvedMajors()
    }

    @Test func `one major drops the types only other majors use`() {
        let v2 = package.major(.v2)

        let items = v2.modules[1].definitions[0]
        #expect(items.referencedTypes.compactMap(\.uuid) == [itemV2.uuid])
        #expect(v2.modules[1].references.compactMap(\.uuid) == [category.uuid])
        #expect(items.operations.map(\.relativePath) == ["/api/v2/items/{id}", "/api/v2/categories"])
    }

    @Test func `the path prefix of a major is configurable`() {
        let operations = package.major(.v2, pathPrefix: "").modules.flatMap(\.definitions).flatMap(\.operations)

        #expect(operations.map(\.relativePath) == ["/api/meta", "/v2/items/{id}", "/v2/categories"])
    }

    @Test func `all majors serve every major from one contract in its own module`() throws {
        let all = package.allMajors()

        #expect(all.modules.map(\.name) == ["Meta", "V1Catalog", "V2Catalog"])
        #expect(package.majors == [.v1, .v2])
        let v1 = all.modules[1].definitions[0]
        let v2 = all.modules[2].definitions[0]
        #expect(v1.operations.map(\.relativePath) == ["/api/v1/items/{id}", "/api/v1/categories"])
        #expect(v2.operations.map(\.relativePath) == ["/api/v2/items/{id}", "/api/v2/categories"])
        #expect(v1.referencedTypes.compactMap(\.uuid) == [item.uuid])
        #expect(v2.referencedTypes.compactMap(\.uuid) == [itemV2.uuid])
        try all.requireResolvedMajors()
    }

    @Test func `a type several majors share keeps one home that outlives any major`() {
        let all = package.allMajors()

        #expect(all.references.compactMap(\.uuid) == [category.uuid])
        #expect(all.modules[1].references.isEmpty)
        #expect(all.modules[2].references.isEmpty)
    }

    @Test func `a type unversioned and versioned operations share keeps one home too`() {
        let tag = ApiTypeSchema.object(typeName: "Tag", properties: [.string("name")])
        let shared = ApiPackage(name: "Api", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Catalog", definitions: [ApiService(name: "Tags", operations: [
                .get(name: "list", path: .relative("/tags"), security: .unsecured, response: .array(tag.asRef)),
                ApiOperation.get(name: "get", path: .relative("/tags/{id}"), security: .unsecured, response: tag.asRef).versioned(.v1)
            ])], references: [tag])
        ])

        let all = shared.allMajors()

        #expect(all.modules.map(\.name) == ["Catalog", "V1Catalog"])
        #expect(all.references.compactMap(\.uuid) == [tag.uuid])
        let modulesDeclareNoTypes = all.modules.allSatisfy(\.references.isEmpty)
        #expect(modulesDeclareNoTypes)
    }

    @Test func `types with one name that several majors share keep their module and service`() {
        func type(_ name: String) -> ApiTypeSchema {
            .object(typeName: name, properties: [.string("name")])
        }
        func list(_ name: String, _ type: ApiTypeSchema) -> ApiOperation {
            .get(name: name, path: .relative("/\(name)"), response: .array(type.asRef))
        }
        let catalogCategory = type("Category"), blogCategory = type("Category"), tag = type("Tag")
        let itemSummary = type("Summary"), storeSummary = type("Summary")
        let all = ApiPackage(name: "Api", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Catalog", definitions: [
                ApiService(name: "Items", operations: [
                    list("categories", catalogCategory).versioned(.v1, .v2),
                    list("items", itemSummary).versioned(.v1, .v2)
                ], references: [itemSummary]),
                ApiService(name: "Stores", operations: [
                    list("stores", storeSummary).versioned(.v1, .v2),
                    list("open_stores", storeSummary)
                ], references: [storeSummary])
            ], references: [catalogCategory]),
            ApiModule(name: "Blog", definitions: [
                ApiService(name: "Posts", operations: [
                    list("topics", blogCategory).versioned(.v1, .v2),
                    list("tags", tag).versioned(.v1, .v2)
                ])
            ], references: [blogCategory, tag])
        ]).allMajors()

        #expect(all.modules.map(\.name) == ["Catalog", "Blog", "V1Catalog", "V1Blog", "V2Catalog", "V2Blog"])
        #expect(all.modules[0].references.map(\.uuid) == [catalogCategory.uuid])
        #expect(all.modules[0].definitions.map(\.name) == ["Items", "Stores"])
        #expect(all.modules[0].definitions.map { $0.referencedTypes.map(\.uuid) } == [[itemSummary.uuid], [storeSummary.uuid]])
        #expect(all.modules[0].definitions.map { $0.operations.map(\.name) } == [[], ["OpenStores"]])
        #expect(all.modules[1].references.map(\.uuid) == [blogCategory.uuid])
        // The only type with its name still moves to the package.
        #expect(all.references.map(\.uuid) == [tag.uuid])
        #expect(all.modules[2...].flatMap { $0.references + $0.definitions.flatMap(\.referencedTypes) }.isEmpty)
    }

    @Test func `types of the package with one name move to the major that uses them`() {
        let ownItem = ApiTypeSchema.object(typeName: "Item", properties: [.string("id")])
        func package(references: [ApiTypeSchema]) -> ApiPackage {
            ApiPackage(name: "Api", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
                ApiModule(name: "Catalog", definitions: [ApiService(name: "Items", operations: [
                    .get(name: "get", path: .relative("/item"), response: item.asRef).versioned(.v1),
                    .get(name: "get", path: .relative("/item"), response: itemV2.asRef).versioned(.v2),
                    .get(name: "own", path: .relative("/own"), response: ownItem.asRef),
                    .get(name: "categories", path: .relative("/categories"), response: .array(category.asRef)).versioned(.v1)
                ])])
            ], references: references)
        }

        let all = package(references: [item, itemV2, ownItem, category]).allMajors()
        #expect(all.references.map(\.uuid) == [ownItem.uuid, category.uuid])
        #expect(all.modules.map(\.name) == ["Catalog", "V1", "V2", "V1Catalog", "V2Catalog"])
        #expect(all.modules[1].references.map(\.uuid) == [item.uuid])
        #expect(all.modules[2].references.map(\.uuid) == [itemV2.uuid])
    }

    @Test func `types of the package join the copy of a module without a name`() {
        let package = ApiPackage(name: "Api", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "", definitions: [ApiService(name: "Items", operations: [
                .get(name: "get", path: .relative("/item"), response: item.asRef).versioned(.v1)
            ])]),
            ApiModule(name: "Catalog", definitions: [ApiService(name: "Products", operations: [
                .get(name: "get", path: .relative("/product"), response: itemV2.asRef).versioned(.v2)
            ])])
        ], references: [item, itemV2])

        let all = package.allMajors()
        #expect(all.modules.map(\.name) == ["V2", "V1", "V2Catalog"])
        #expect(all.modules[0].references.map(\.uuid) == [itemV2.uuid])
        #expect(all.modules[1].references.map(\.uuid) == [item.uuid])
        #expect(all.modules[1].definitions.map(\.name) == ["Items"])
    }

    @Test(arguments: [
        ("/", "/v2/items/{id}"), ("", "/v2/items/{id}"), ("/api/", "/api/v2/items/{id}"), ("api", "/api/v2/items/{id}"),
        ("//shop//api//", "/shop/api/v2/items/{id}")
    ])
    func `extra slashes in the path prefix make no difference`(pathPrefix: String, path: String) {
        for resolved in [package.major(.v2, pathPrefix: pathPrefix), package.allMajors(pathPrefix: pathPrefix)] {
            let paths = resolved.modules.flatMap(\.definitions).flatMap(\.operations).map(\.relativePath)
            #expect(paths.contains(path))
            #expect(!paths.contains { $0?.contains("//") == true })
        }
    }

    @Test func `a contract with majors is validated as the servers generate it`() throws {
        let list = ApiOperation.get(name: "list", path: .relative("/items"))
        func package(_ operations: ApiOperation...) -> ApiPackage {
            ApiPackage(name: "Api", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
                ApiModule(name: "Catalog", definitions: [ApiService(name: "Items", operations: operations)])
            ])
        }
        try package(list.versioned(.v1), list.versioned(.v2), list).validateContract()

        #expect(throws: ApiValidationError.failed("Operation V2Catalog.Items.List is declared more than once")) {
            try package(list.versioned(.v1, .v2), list.versioned(.v2)).validateContract()
        }
    }

    @Test func `a contract with pending majors names the projection to use`() {
        let error = #expect(throws: ApiValidationError.self) {
            try package.requireResolvedMajors()
        }
        #expect(error?
            .localizedDescription == "Operations Catalog.Items.Get, Catalog.Items.Categories belong to API majors; generate each major from package.major(_:), or every major from package.allMajors()")
    }

    @Test func `operations share a path only when they are served in different majors`() throws {
        func package(unversioned path: String) -> ApiPackage {
            ApiPackage(name: "Api", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
                ApiModule(name: "Catalog", definitions: [ApiService(name: "Items", operations: [
                    .get(name: "old", path: .relative("/items")).versioned(.v1),
                    .get(name: "new", path: .relative("/items")).versioned(.v2),
                    .get(name: "plain", path: .relative(path))
                ])])
            ])
        }
        try package(unversioned: "/items").validateContract()

        #expect(throws: ApiValidationError.failed(
            "Operations Catalog.Items.Plain and V1Catalog.Items.Old have the same route: GET /api/v1/items and GET /api/v1/items",
        )) {
            try package(unversioned: "/api/v1/items").validateContract()
        }
    }

    @Test func `a contract without majors is unchanged by the projections`() throws {
        let plain = ApiPackage(name: "Api", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Meta", definitions: [ApiService(name: "Info", operations: [
                .get(name: "meta", path: .relative("/meta"), security: .unsecured)
            ])])
        ])

        #expect(plain.majors.isEmpty)
        #expect(plain.allMajors().modules.flatMap(\.definitions).flatMap(\.operations).map(\.relativePath) == ["/meta"])
        #expect(plain.major(.v1).modules.flatMap(\.definitions).flatMap(\.operations).map(\.relativePath) == ["/meta"])
        try plain.requireResolvedMajors()
    }
}

private extension ApiOperation {
    var relativePath: String? {
        if case let .relative(value) = path {
            return value
        }
        return nil
    }
}
