import Foundation
import GeneratorModels

private let note = ApiTypeSchema.object("Note") { ApiModelProperty.string("text") }
private let extras = ["content_type", "extra", "extras", "encoder", "decoder", "container", "value"]

private func envelope(_ name: String, data: String) -> ApiTypeSchema {
    .dynamicObject(
        typeName: name,
        objectTypePropertyName: "kind",
        objectDataPropertyName: data,
        alternateObjectDataPropertyName: "body",
        objectTypes: [(objectTypeName: "note", objectTypeRawName: "note", objectType: note.asRef)],
        extraProperties: extras.map { .string($0) },
    )
}

private let nested = envelope("NestedEnvelope", data: "payload")
private let flat = envelope("FlatEnvelope", data: "__self__")

extension EdgeCase {
    /// Dynamic objects whose extra properties have the names that the code around them uses.
    static let dynamicObjectExtras = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Messaging") {
            ApiService(name: "Envelopes", references: [note, nested, flat]) {
                ApiOperation.post(name: "nested", path: .relative("/nested"), request: nested.asRef, response: nested.asRef, acceptableStatuses: [200])
                ApiOperation.post(name: "flat", path: .relative("/flat"), request: flat.asRef, response: flat.asRef, acceptableStatuses: [200])
            }
        }
    })
}
