import Foundation
import GeneratorModels

private let category = ApiTypeSchema.object("Category") { ApiModelProperty.string("name") }

extension EdgeCase {
    /// A reference that only has the name of a model that two services declare.
    static let sharedModelByName = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Shop") {
            ApiService(name: "Products", references: [category]) {
                ApiOperation.get(name: "category", path: .relative("/products/category"), response: .reference(typeName: "Category"))
            }
            ApiService(name: "Posts", references: [category]) {
                ApiOperation.get(name: "category", path: .relative("/posts/category"), response: category.asRef)
            }
        }
    })
}
