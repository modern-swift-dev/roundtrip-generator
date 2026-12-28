import Foundation
import GeneratorModels

private let item = ApiTypeSchema.object("Item", protocols: ["Sendable"], isValueType: false) { ApiModelProperty.string("name") }

extension EdgeCase {
    /// A class model that conforms to `Sendable`, which Swift does not allow for a class with variables.
    static let sendableClassModel = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Shop") {
            ApiService(name: "Items", references: [item]) {
                ApiOperation.get(name: "get", path: .relative("/item"), response: item.asRef)
            }
        }
    }, refusals: [
        .swift: "Class model Item cannot conform to Sendable",
        .vapor: "Class model Item cannot conform to Sendable"
    ])
}
