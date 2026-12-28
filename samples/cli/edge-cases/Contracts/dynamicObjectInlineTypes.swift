import Foundation
import GeneratorModels

private let shape = ApiTypeSchema.dynamicObject(
    typeName: "Shape",
    objectTypes: [
        (objectTypeName: "Circle", objectTypeRawName: "circle", objectType: .object("CircleData") {
            ApiModelProperty.int32("radius")
            ApiModelProperty.object("fill", of: .stringEnum(typeName: "Fill", values: [(name: "solid", rawName: "solid")]))
        }),
        (objectTypeName: "Path", objectTypeRawName: "path", objectType: .object("PathData") {
            ApiModelProperty.object("points", of: .array(.object("Point") { ApiModelProperty.int32("x") }))
        })
    ],
    extraProperties: [
        ApiModelProperty.object("state", of: .stringEnum(typeName: "State", values: [(name: "on", rawName: "on"), (name: "off", rawName: "off")])),
        ApiModelProperty.object("layer", of: .intEnum(typeName: "Layer", values: [(name: "back", rawValue: 0), (name: "front", rawValue: 1)])).optional,
        ApiModelProperty.object("origin", of: .object("Origin") { ApiModelProperty.int32("x") }),
        ApiModelProperty.object("marks", of: .array(.stringEnum(typeName: "Mark", values: [(name: "dot", rawName: "dot")]))),
        ApiModelProperty.object("notes", of: .keyedByString(.object("Note") { ApiModelProperty.string("text") }))
    ],
)

extension EdgeCase {
    /// A dynamic object whose payloads and extra properties are declared inline.
    static let dynamicObjectInlineTypes = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Drawing") {
            ApiService(name: "Shapes", references: [shape]) {
                ApiOperation.put(name: "replace", path: .relative("/shape"), request: shape.asRef, response: shape.asRef)
            }
        }
    })
}
