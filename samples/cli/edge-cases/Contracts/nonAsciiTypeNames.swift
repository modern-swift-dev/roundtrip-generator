import Foundation
import GeneratorModels

private let types = ["Café", "日本", "Straße"].map { name in
    ApiTypeSchema.object(name) { ApiModelProperty.string("name") }
}

extension EdgeCase {
    /// Models whose names have other letters than ASCII, which OpenAPI does not allow in the name of a component.
    static let nonAsciiTypeNames = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Places") {
            ApiService(name: "Names", references: types) {
                for (index, type) in types.enumerated() {
                    ApiOperation.post(name: "echo\(index)", path: .relative("/names/\(index)"), request: type.asRef, response: type.asRef)
                }
            }
        }
    })
}
