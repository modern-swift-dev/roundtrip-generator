import Foundation
import GeneratorModels

private let item = ApiTypeSchema.object("Item") { ApiModelProperty.string("name") }
private let items = ApiTypeSchema.genericReference(typeName: "PagedResults", genericTypes: [item.asRef])

extension EdgeCase {
    /// Pages of every authorization policy, with and without headers and cookies, in two services.
    static let pagedResults = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Shop", references: [item]) {
            ApiService(name: "Products") {
                ApiOperation.get(name: "list", path: .relative("/products"), security: .unsecured, response: items)
                ApiOperation.get(
                    name: "listDrafts",
                    path: .relative("/drafts"),
                    security: .secured,
                    parameters: [
                        .header("Accept", .string()).optional,
                        .cookie("session", .string(), propertyName: "session").optional
                    ],
                    response: items,
                    acceptableStatuses: [200, 206],
                )
            }
            ApiService(name: "Orders") {
                ApiOperation.get(name: "list", path: .relative("/orders"), security: .optional, response: items)
            }
        }
    })
}
