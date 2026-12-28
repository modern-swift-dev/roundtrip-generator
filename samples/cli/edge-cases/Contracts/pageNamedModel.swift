import Foundation
import GeneratorModels

private let user = ApiTypeSchema.object("User") { ApiModelProperty.string("name") }
private let summary = ApiTypeSchema.object("PagedResultsUser") { ApiModelProperty.int32("pages") }

extension EdgeCase {
    /// A model with the name that the OpenAPI document gives to a page of another model.
    static let pageNamedModel = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Admin") {
                ApiService(name: "Users", references: [user, summary]) {
                    ApiOperation.get(name: "list", path: .relative("/users"), response: .genericReference(typeName: "PagedResults", genericTypes: [user.asRef]))
                    ApiOperation.get(name: "summary", path: .relative("/users/summary"), response: summary.asRef)
                }
            }
        },
        refusals: [.openapi: "PagedResultsUser and PagedResults<User> would both be the OpenAPI component PagedResultsUser"],
    )
}
