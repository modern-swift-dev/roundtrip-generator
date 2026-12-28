import Foundation
import GeneratorModels

private let circle = ApiTypeSchema.object("Circle") { ApiModelProperty.double("radius") }
private let square = ApiTypeSchema.object("Square") { ApiModelProperty.double("side") }

private func shape(_ typeName: String, dataProperty: String = "size", extraProperties: [ApiModelProperty] = []) -> ApiTypeSchema {
    .dynamicObject(
        typeName: typeName,
        objectTypePropertyName: "kind",
        objectDataPropertyName: dataProperty,
        objectTypes: [
            (objectTypeName: "circle", objectTypeRawName: "circle", objectType: circle.asRef),
            (objectTypeName: "square", objectTypeRawName: "square", objectType: square.asRef)
        ],
        extraProperties: extraProperties,
    )
}

private let registered = shape("RegisteredShape")

extension EdgeCase {
    /// REST resources over dynamic objects, with extra properties, encoded in themselves, and over a reference to one.
    static let dynamicObjectResources = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiRestResourceGroup(name: "Drawing", references: [circle, square, registered], resources: [
                ApiRestResource(dataType: shape("Shape")),
                ApiRestResource(
                    dataType: shape("NamedShape", extraProperties: [.string("name")]),
                    identifier: .uuid(),
                    metadataProperties: [.date("created_at", propertyName: "createdAt")],
                ),
                ApiRestResource(dataType: shape("InlineShape", dataProperty: "__self__"), identifierProperty: .string("shape_key", propertyName: "shapeKey"), identifierPathParamType: .string()),
                ApiRestResource(dataType: registered.asRef),
                ApiRestResource(dataType: .dynamicObject(
                    typeName: "Pattern",
                    objectTypes: [(objectTypeName: "dots", objectTypeRawName: "dots", objectType: .object("DotsData") { ApiModelProperty.int("count") })],
                ))
            ]).module()
        },
    )
}
