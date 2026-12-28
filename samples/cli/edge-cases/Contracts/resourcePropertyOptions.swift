import Foundation
import GeneratorModels

private let label = ApiTypeSchema.object("Label", protocols: ["Hashable"]) { ApiModelProperty.string("text") }

private func consent(_ typeName: String, protocols: [String] = [], isValueType: Bool = true) -> ApiTypeSchema {
    .object(typeName: typeName, properties: [
        .string("email", equatable: true, hashable: true),
        .string("comment", equatable: true).optional,
        .string("nickname", hashable: true).omittable,
        .date("signed_at", propertyName: "signedAt", equatable: true).omittable,
        .ref("label", of: label, hashable: true),
        .arrayOfRef("labels", of: label).omittable,
        .keyedByString("counts", valueType: .int()).optional,
        .boolLiteral("accepted", value: true),
        .boolLiteral("declined", value: false, required: false),
        .boolLiteral("reviewed", value: true).omittable,
        .string("internal_note", propertyName: "internalNote").unpublished
    ], protocols: protocols, isValueType: isValueType)
}

extension EdgeCase {
    /// REST resources whose models have equatable, hashable, omittable, unpublished and fixed properties.
    static let resourcePropertyOptions = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiRestResourceGroup(name: "Legal", references: [label], resources: [
                ApiRestResource(dataType: consent("Consent")),
                ApiRestResource(dataType: consent("ComparedConsent", protocols: ["Equatable"])),
                ApiRestResource(dataType: consent("HashedConsent", protocols: ["Hashable"]))
            ]).module()
        },
    )
}
