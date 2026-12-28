import Foundation
import GeneratorModels

private let note = ApiTypeSchema.object("Note") { ApiModelProperty.string("text") }
private let envelope = ApiTypeSchema.dynamicObject(
    typeName: "Envelope",
    objectTypePropertyName: "kind",
    objectDataPropertyName: "data",
    objectTypes: [(objectTypeName: "note", objectTypeRawName: "note", objectType: note.asRef)],
    extraProperties: [.string("payload"), .date("object_type").optional],
)

private let kotlinError = "dynamic object Envelope has duplicate payload property names: [\"payload\"]"

extension EdgeCase {
    /// Operations and extra properties named like members that the TypeScript targets generate.
    static let generatedMemberNames = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Shop") {
                ApiService(name: "Orders", references: [note, envelope]) {
                    ApiOperation.get(name: "client", path: .relative("/client"), security: .secured, response: note.asRef)
                    ApiOperation.get(name: "request", path: .relative("/request"), response: note.asRef)
                    ApiOperation.post(name: "constructor", path: .relative("/envelopes"), request: envelope.asRef, response: envelope.asRef, acceptableStatuses: [200])
                }
            }
        },
        refusals: [.kotlin: kotlinError, .android: kotlinError, .spring: kotlinError],
    )
}
