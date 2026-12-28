import Foundation
import GeneratorModels

private let category = ApiTypeSchema.object("Category") { ApiModelProperty.string("name") }
private let productV1 = ApiTypeSchema.object("Product") { ApiModelProperty.string("name") }
private let productV2 = ApiTypeSchema.object("Product") { ApiModelProperty.string("title") }
private let productId = ApiParameter.path("product_id", .int64())

extension EdgeCase {
    /// The example of the guide: each major has its own `Product`, in the service they share.
    static let apiMajors = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused, modules: [
        ApiModule(name: "Catalog", definitions: [
            ApiService(name: "Products", operations: [
                .get(name: "listCategories", path: .relative("/categories"), response: .array(category.asRef))
                    .versioned(.v1, .v2),
                .get(name: "get", path: .relative("/products/{product_id}"), parameters: [productId], response: productV1.asRef)
                    .versioned(.v1),
                .get(name: "get", path: .relative("/products/{product_id}"), parameters: [productId], response: productV2.asRef)
                    .versioned(.v2)
            ], references: [productV1, productV2])
        ], references: [category])
    ]))
}
