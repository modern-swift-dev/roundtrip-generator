import Foundation
import GeneratorModels

private let shelf = ApiTypeSchema.object("Shelf") {
    ApiModelProperty.string("name")
    ApiModelProperty.object("size", of: .object("Size") { ApiModelProperty.int("width") }, equatable: true)
}

extension EdgeCase {
    /// A property that its model is compared by, and whose inline type cannot be compared.
    static let comparedInlineObject = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Library") {
                ApiService(name: "Shelves", references: [shelf]) {
                    ApiOperation.post(name: "save", path: .relative("/shelves"), request: shelf.asRef)
                }
            }
        },
        refusals: [.swift: "the type Size of its property size is not", .vapor: "the type Size of its property size is not"],
    )
}
