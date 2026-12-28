import Foundation
import GeneratorModels

private let shape = ApiTypeSchema.dynamicObject(
    typeName: "Shape",
    objectTypes: [(objectTypeName: "Circle", objectTypeRawName: "circle", objectType: .object("Circle") { ApiModelProperty.int32("radius") })],
)

private let kotlinError = "dynamic object Shape has inline types with the name of a variant, of its serializer or of each other: [\"Circle\"]"

extension EdgeCase {
    /// A dynamic object whose variant has the name of its inline payload. The Kotlin targets nest both in the dynamic object.
    static let inlineVariantPayloadName = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Drawing") {
                ApiService(name: "Shapes", references: [shape]) {
                    ApiOperation.put(name: "replace", path: .relative("/shape"), request: shape.asRef, response: shape.asRef)
                }
            }
        },
        refusals: [.kotlin: kotlinError, .android: kotlinError, .spring: kotlinError],
    )
}
