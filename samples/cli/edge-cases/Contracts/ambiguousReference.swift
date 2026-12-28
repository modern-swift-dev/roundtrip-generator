import Foundation
import GeneratorModels

private let shopCategory = ApiTypeSchema.object("Category") { ApiModelProperty.string("name") }
private let blogCategory = ApiTypeSchema.object("Category") { ApiModelProperty.int32("rank") }

extension EdgeCase {
    /// A reference that only has a name, which a model of each module has.
    static let ambiguousReference = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Catalog", references: [shopCategory]) {
            ApiService(name: "Products") {
                ApiOperation.get(name: "category", path: .relative("/products/category"), response: shopCategory.asRef)
            }
        }
        ApiModule(name: "Blog") {
            ApiService(name: "Posts", references: [blogCategory]) {
                ApiOperation.get(name: "category", path: .relative("/posts/category"), response: .reference(typeName: "Category"))
            }
        }
    }, refusals: .everyTarget("Operation Blog.Posts.Category: the reference Category is ambiguous"))
}
