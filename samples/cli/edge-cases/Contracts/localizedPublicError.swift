import Foundation
import GeneratorModels

private let failure = ApiTypeSchema.object("Failure") { ApiModelProperty.string("reason") }

extension EdgeCase {
    /// A public error with a type that Express cannot validate.
    static let localizedPublicError = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Shop") {
            ApiService(name: "Items", references: [failure]) {
                ApiOperation.get(
                    name: "list",
                    path: .relative("/items"),
                    security: .unsecured,
                    publicErrors: [.init(status: 409, response: .json(.genericReference(typeName: "LocalizedData", genericTypes: [failure.asRef])))],
                )
            }
        }
    }, refusals: [.express: "public error 409 with the external type LocalizedData"])
}
