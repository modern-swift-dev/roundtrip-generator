import Foundation
import GeneratorModels

private let note = ApiTypeSchema.object("Note") { ApiModelProperty.string("text") }
private let entry = ApiTypeSchema.dynamicObject(
    typeName: "Entry",
    objectTypePropertyName: "kind",
    objectTypes: [(objectTypeName: "note", objectTypeRawName: "note", objectType: note.asRef)],
    extraProperties: [
        ApiModelProperty(rawName: "format", propertyName: "format", dataType: .object(typeName: "Serializer", properties: [.string("name")]))
    ],
)

private let kotlinError = "dynamic object Entry has inline types with the name of a variant, of its serializer or of each other: [\"Serializer\"]"

extension EdgeCase {
    /// An inline object named like the serializer that Kotlin nests in a dynamic object.
    static let inlineTypeNamedSerializer = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Shop") {
            ApiService(name: "Entries", references: [note, entry]) {
                ApiOperation.get(name: "get", path: .relative("/entry"), response: entry.asRef)
            }
        }
    }, refusals: [.kotlin: kotlinError, .android: kotlinError, .spring: kotlinError])
}
