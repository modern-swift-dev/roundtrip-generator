import Foundation
import GeneratorModels

private let secret = ApiTypeSchema.object("Secret") { ApiModelProperty.string("token") }

extension EdgeCase {
    /// A public operation that names a model of an internal module without its schema.
    static let internalTypeByName = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Shop") {
                ApiService(name: "Items") {
                    ApiOperation.get(name: "get", path: .relative("/items"), response: .reference(typeName: "Secret"))
                }
            }
            ApiModule(name: "Probes", references: [secret]) {}.internal()
        },
        // The Swift client refuses every type of another module.
        refusals: [
            .swift: "missing reference Secret",
            .openapi: "Public operation Shop.Items.Get refers to Secret, defined in internal module Probes"
        ],
    )
}
