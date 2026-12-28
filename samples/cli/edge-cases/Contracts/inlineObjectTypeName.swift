import Foundation
import GeneratorModels

private let envelope = ApiTypeSchema.dynamicObject(
    typeName: "Envelope",
    objectTypePropertyName: "kind",
    objectDataPropertyName: "payload",
    alternateObjectDataPropertyName: "data",
    objectTypes: [(objectTypeName: "note", objectTypeRawName: "note", objectType: .object("ObjectType") { ApiModelProperty.string("text") })],
)

extension EdgeCase {
    /// An inline payload named like the type that the Swift client nests in every dynamic object.
    static let inlineObjectTypeName = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Messaging") {
                ApiService(name: "Envelopes", references: [envelope]) {
                    ApiOperation.post(name: "send", path: .relative("/envelopes"), request: envelope.asRef)
                }
            }
        },
        // The Kotlin targets do not declare inline payloads of dynamic objects yet.
        targets: .all(except: .kotlin, .android, .spring),
        refusals: [.swift: "would declare the type MessagingEnvelopesApi.Envelope.ObjectType twice"],
    )
}
