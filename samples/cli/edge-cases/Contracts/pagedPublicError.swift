import Foundation
import GeneratorModels

private let failure = ApiTypeSchema.object("Failure") { ApiModelProperty.string("reason") }

extension EdgeCase {
    /// A public error whose body is pages of a declared model.
    static let pagedPublicError = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Shop") {
            ApiService(name: "Items", references: [failure]) {
                ApiOperation.get(
                    name: "list",
                    path: .relative("/items"),
                    security: .unsecured,
                    publicErrors: [.init(status: 409, response: .json(.genericReference(typeName: "PagedResults", genericTypes: [failure.asRef])))],
                )
            }
        }
    })
}
