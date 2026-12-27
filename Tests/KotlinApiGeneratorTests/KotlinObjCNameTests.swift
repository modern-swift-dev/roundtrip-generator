import Foundation
import GeneratorModels
@testable import KotlinApiGenerator
import Testing

/// Kotlin/Native exports every class under its simple name, and appends underscores to the later of two classes that
/// share one, in declaration order. Generated declarations name themselves instead, so their Swift names stay stable.
struct KotlinObjCNameTests {
    @Test func `operations and models are named in swift after the module and service they belong to`() throws {
        let files = try generated(options: KotlinGeneratorOptions())

        let operation = try contents(of: "api/catalog/products/GetOperation.kt", in: files)
        #expect(operation.hasPrefix("""
        // Generated code. Do not edit. Generator: KotlinApiGenerator.
        @file:OptIn(ExperimentalObjCName::class)

        package com.example.api.catalog.products
        """))
        #expect(operation.contains("import kotlin.experimental.ExperimentalObjCName\nimport kotlin.native.ObjCName\n"))
        #expect(operation.contains("""
        @ObjCName("CatalogProductsGetOperation")
        object GetOperation {
        """))
        #expect(try contents(of: "api/catalog/products/models/Product.kt", in: files).contains("""
        @ObjCName("CatalogProductsProduct")
        @Serializable
        """))
        #expect(try contents(of: "api/catalog/products/models/Availability.kt", in: files).contains("""
        @ObjCName("CatalogProductsAvailability")
        @Serializable(with = Availability.Serializer::class)
        enum class Availability(
        """))
        #expect(try contents(of: "api/catalog/shared/Category.kt", in: files).contains("""
        @ObjCName("CatalogCategory")
        @Serializable
        """))
    }

    @Test func `declarations already named after their scope keep their name`() throws {
        let files = try generated(options: KotlinGeneratorOptions())

        for path in ["api/AuditStamp.kt", "api/catalog/products/CatalogProductsApi.kt", "api/ApiModules.kt"] {
            let source = try contents(of: path, in: files)
            #expect(!source.contains("ObjCName"), "\(path)")
        }
    }

    @Test func `a major's client prefixes the swift name of every declaration`() throws {
        let files = try generated(options: .existingProject(basePackage: "com.example.apiv1", runtimePackage: "com.example.api", objCNamePrefix: "V1"))

        #expect(try contents(of: "apiv1/AuditStamp.kt", in: files).contains("@ObjCName(\"V1AuditStamp\")\n@Serializable"))
        #expect(try contents(of: "apiv1/catalog/shared/Category.kt", in: files).contains("@ObjCName(\"V1CatalogCategory\")"))
        #expect(try contents(of: "apiv1/catalog/products/models/Product.kt", in: files).contains("@ObjCName(\"V1CatalogProductsProduct\")"))
        #expect(try contents(of: "apiv1/catalog/products/GetOperation.kt", in: files).contains("@ObjCName(\"V1CatalogProductsGetOperation\")"))
        let service = try contents(of: "apiv1/catalog/products/CatalogProductsApi.kt", in: files)
        #expect(service.contains("@file:OptIn(ExperimentalObjCName::class)"))
        #expect(service.contains("@ObjCName(\"V1CatalogProductsApi\")\ninterface CatalogProductsApi {"))
        #expect(service.contains("@ObjCName(\"V1CatalogProductsApiService\")\nclass CatalogProductsApiService("))
        let modules = try contents(of: "apiv1/ApiModules.kt", in: files)
        #expect(modules.contains("@ObjCName(\"V1CatalogApiModule\")\ndata class CatalogApiModule("))
        #expect(modules.contains("@ObjCName(\"V1ApiModules\")\ndata class ApiModules("))
    }

    @Test func `the swift name prefix must be an identifier`() {
        for prefix in ["", "v-1", "1V", "V 1"] {
            let options = KotlinGeneratorOptions.existingProject(objCNamePrefix: prefix)

            #expect(throws: KotlinGeneratorError.invalidObjCNamePrefix(prefix)) {
                try KotlinApiPackageGenerator(package: package, options: options).generatedFiles()
            }
        }
    }

    private func generated(options: KotlinGeneratorOptions) throws -> [KotlinGeneratedTextFile] {
        try KotlinApiPackageGenerator(package: package, options: options).generatedFiles()
    }

    private func contents(of path: String, in files: [KotlinGeneratedTextFile]) throws -> String {
        try #require(files.first { $0.relativePath.hasSuffix("/com/example/\(path)") }, "\(path)").contents
    }

    private var package: ApiPackage {
        let auditStamp = ApiTypeSchema.object(typeName: "AuditStamp", properties: [.string("by")])
        let category = ApiTypeSchema.object(typeName: "Category", properties: [.string("name")])
        let availability = ApiTypeSchema.stringEnum(
            typeName: "Availability",
            values: [(name: "InStock", rawName: "in_stock"), (name: "SoldOut", rawName: "sold_out")],
        )
        let product = ApiTypeSchema.object(typeName: "Product", properties: [
            .string("title"),
            .ref("category", of: category),
            .ref("availability", of: availability),
            .ref("audit", of: auditStamp)
        ])
        return ApiPackage(
            name: "Shop",
            targetDirUrl: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true),
            modules: [
                ApiModule(
                    name: "Catalog",
                    definitions: [
                        ApiService(
                            name: "Products",
                            operations: [.get(name: "get", path: .relative("/products"), security: .unsecured, response: product.asRef)],
                            references: [product, availability],
                        )
                    ],
                    references: [category],
                )
            ],
            references: [auditStamp],
        )
    }
}
