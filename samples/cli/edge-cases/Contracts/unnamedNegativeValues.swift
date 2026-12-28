import Foundation
import GeneratorModels

private let direction = ApiTypeSchema.intEnum(typeName: "Direction", values: [(name: nil, rawValue: -1), (name: nil, rawValue: 0), (name: nil, rawValue: 1)])
private let move = ApiTypeSchema.object("Move") {
    ApiModelProperty.object("back", of: .intEnum(typeName: "Step", values: [(name: nil, rawValue: -1), (name: nil, rawValue: 1)], initialValue: -1))
    ApiModelProperty.ref("direction", of: direction)
}

extension EdgeCase {
    /// Integer enum values without names, of which one is the negative of another.
    static let unnamedNegativeValues = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Board") {
            ApiService(name: "Moves", references: [direction, move]) {
                ApiOperation.post(
                    name: "make",
                    path: .relative("/moves"),
                    parameters: [.query("direction", .intEnumValue(type: direction))],
                    request: move.asRef,
                    response: move.asRef,
                )
            }
        }
    })
}
