import Foundation
import GeneratorModels

private let note = ApiTypeSchema.object("Note") { ApiModelProperty.string("text") }
private let entry = ApiTypeSchema.dynamicObject(
    typeName: "Entry",
    objectTypePropertyName: "kind",
    objectDataPropertyName: "data",
    objectTypes: [(objectTypeName: "note", objectTypeRawName: "note", objectType: note.asRef)],
    extraProperties: [.string("note_kind", propertyName: "kind"), .int("size", propertyName: "data")],
)
private let merged = ApiTypeSchema.dynamicObject(
    typeName: "Merged",
    objectTypePropertyName: "type",
    objectDataPropertyName: "__self__",
    objectTypes: [(objectTypeName: "note", objectTypeRawName: "note", objectType: note.asRef)],
    extraProperties: [.string("extra"), .string("self").optional],
)

extension EdgeCase {
    /// Extra properties of dynamic objects whose names in code are JSON names of the object: its discriminator and payload.
    static let extraPropertyWireNames = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Shop") {
            ApiService(name: "Entries", references: [note, entry, merged]) {
                ApiOperation.post(name: "send", path: .relative("/entries"), request: entry.asRef, response: entry.asRef, acceptableStatuses: [200])
                ApiOperation.post(name: "merge", path: .relative("/merged"), request: merged.asRef, response: merged.asRef, acceptableStatuses: [200])
            }
        }
    })
}
