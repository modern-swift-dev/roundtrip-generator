import Foundation
import GeneratorModels

private let state = ApiTypeSchema.object("State", protocols: ["Hashable"]) {
    ApiModelProperty.string("name", equatable: true)
    ApiModelProperty.stringEnum("state", values: ["open", "closed"], equatable: true)
}

extension EdgeCase {
    /// An inline enum with the name of the model that declares it.
    static let inlineEnumNamedLikeParent = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Shop") {
                ApiService(name: "Doors", references: [state]) {
                    ApiOperation.post(name: "save", path: .relative("/doors"), request: state.asRef)
                }
            }
        },
        refusals: [.typescript: "has duplicate generated type names", .express: "type name collision for State", .openapi: "would both be the OpenAPI component"],
    )
}
