import Foundation
import GeneratorModels

private let point = ApiTypeSchema.object("Point", protocols: ["Hashable"]) {
    ApiModelProperty.int("x")
    ApiModelProperty.int("y")
    ApiModelProperty.date("seen_at").optional
}

private let label = ApiTypeSchema.object("Label", protocols: ["Equatable"]) {
    ApiModelProperty.string("text")
    ApiModelProperty.array("points", of: point.asRef)
    ApiModelProperty.binary("icon").optional
}

/// Only the flagged properties count, so the type of the others does not matter.
private let row = ApiTypeSchema.object("Row", protocols: ["Hashable"]) {
    ApiModelProperty.int64("id", equatable: true)
    ApiModelProperty.object("cells", of: .object("Cells") { ApiModelProperty.string("first") })
}

private let shape = ApiTypeSchema.dynamicObject(
    typeName: "Shape",
    objectTypes: [(objectTypeName: "point", objectTypeRawName: "point", objectType: point.asRef)],
    extraProperties: [.string("name")],
)

private let drawing = ApiTypeSchema.object("Drawing") {
    ApiModelProperty.ref("shape", of: shape, hashable: true)
    ApiModelProperty.array("rows", of: row.asRef, equatable: true)
}

/// A class is compared by identity unless properties are flagged.
private let canvas = ApiTypeSchema.object("Canvas", protocols: ["Hashable", "@unchecked Sendable"], isValueType: false) {
    ApiModelProperty.string("title")
    ApiModelProperty.ref("drawing", of: drawing)
}

private let layer = ApiTypeSchema.object("Layer", protocols: ["Hashable", "@unchecked Sendable"], isValueType: false) {
    ApiModelProperty.int64("id", equatable: true)
    ApiModelProperty.string("title")
}

extension EdgeCase {
    /// Models that are `Equatable` or `Hashable` through protocols, flagged properties, or both.
    static let modelEquality = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Studio") {
            ApiService(name: "Drawings", references: [point, label, row, shape, drawing, canvas, layer]) {
                for model in [point, label, row, shape, drawing, canvas, layer] {
                    let name = model.typeName ?? ""
                    ApiOperation.post(name: "save\(name)", path: .relative("/\(name.lowercased())"), request: model.asRef, response: model.asRef)
                }
            }
        }
    })
}
