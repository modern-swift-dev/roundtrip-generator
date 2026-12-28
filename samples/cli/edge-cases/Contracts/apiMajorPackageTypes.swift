import Foundation
import GeneratorModels

private let money = ApiTypeSchema.object("Money") { ApiModelProperty.string("amount") }
private let productV1 = ApiTypeSchema.object("Product") {
    ApiModelProperty.string("name")
    ApiModelProperty.ref("price", of: money)
}

private let productV2 = ApiTypeSchema.object("Product") {
    ApiModelProperty.string("title")
    ApiModelProperty.arrayOfRef("prices", of: money)
}

extension EdgeCase {
    /// Types of the package with one name, each used by one major only.
    static let apiMajorPackageTypes = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused, modules: [
        ApiModule(name: "Catalog", definitions: [
            ApiService(name: "Products", operations: [
                .post(name: "save", path: .relative("/products"), request: productV1.asRef, response: productV1.asRef).versioned(.v1),
                .post(name: "save", path: .relative("/products"), request: productV2.asRef, response: productV2.asRef).versioned(.v2)
            ])
        ]),
        ApiModule(name: "Search", definitions: [
            ApiService(name: "Products", operations: [
                .get(name: "find", path: .relative("/search"), response: .array(productV1.asRef)).versioned(.v1),
                .get(name: "find", path: .relative("/search"), response: .array(productV2.asRef)).versioned(.v2)
            ])
        ])
    ], references: [productV1, productV2, money]))
}
