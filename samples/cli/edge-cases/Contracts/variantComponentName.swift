import Foundation
import GeneratorModels

private let circle = ApiTypeSchema.object("Circle") { ApiModelProperty.double("radius") }
private let shape = ApiTypeSchema.dynamicObject(
    typeName: "Shape",
    objectTypes: [(objectTypeName: "Circle", objectTypeRawName: "circle", objectType: circle.asRef)],
)
private let clashing = ApiTypeSchema.object("ShapeCircleVariant") { ApiModelProperty.string("name") }

extension EdgeCase {
    /// A model with the name that the OpenAPI document gives to a variant of a dynamic object.
    static let variantComponentName = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Drawing") {
                ApiService(name: "Shapes", references: [circle, shape, clashing]) {
                    ApiOperation.get(name: "shape", path: .relative("/shape"), response: shape.asRef)
                    ApiOperation.get(name: "variant", path: .relative("/variant"), response: clashing.asRef)
                }
            }
        },
        refusals: [.openapi: "would both be the OpenAPI component"],
    )
}
