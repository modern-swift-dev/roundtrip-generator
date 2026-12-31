import Foundation
import GeneratorModels

private let consent = ApiTypeSchema.object(typeName: "Consent", properties: [
    .boolLiteral("terms_accepted", propertyName: "termsAccepted", value: true),
    .boolLiteral("in", value: false, required: false),
    .bool("newsletter").optional
], isValueType: false)
private let answer = ApiTypeSchema.dynamicObject(
    typeName: "Answer",
    objectTypePropertyName: "kind",
    objectDataPropertyName: "data",
    objectTypes: [("consent", "consent", consent.asRef), ("text", "text", .string())],
    extraProperties: [.boolLiteral("container", value: true), .boolLiteral("class", value: false, required: false)],
)

extension EdgeCase {
    /// Fixed boolean values in a class and beside the payload of a dynamic object, with names that need escaping.
    static let fixedBooleans = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Shop") {
            ApiService(name: "Consents", references: [consent, answer]) {
                ApiOperation.post(name: "create", path: .relative("/consents"), request: consent.asRef)
                ApiOperation.put(name: "replace", path: .relative("/consents"), request: .array(answer.asRef))
            }
        }
    })
}
