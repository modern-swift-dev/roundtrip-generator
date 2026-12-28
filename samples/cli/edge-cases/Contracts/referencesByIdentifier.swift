import Foundation
import GeneratorModels

private let colorID = UUID()
private let color = ApiTypeSchema.stringEnum(typeName: "Color", values: [(name: "red", rawName: "red"), (name: "blue", rawName: "blue")], initialValue: "blue", uuid: colorID)
private let labelID = UUID()
private let label = ApiTypeSchema.object(typeName: "Label", properties: [
    .string("text"),
    .object("color", of: .reference(typeName: "Color", uuid: colorID))
], protocols: ["Hashable"], uuid: labelID)
private let markID = UUID()
private let mark = ApiTypeSchema.dynamicObject(
    typeName: "Mark",
    objectTypePropertyName: "type",
    objectDataPropertyName: "data",
    objectTypes: [(objectTypeName: "label", objectTypeRawName: "label", objectType: .reference(typeName: "Label", uuid: labelID))],
    uuid: markID,
)

extension EdgeCase {
    /// References that only carry the identifier, or only the name, of a model declared elsewhere.
    static let referencesByIdentifier = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused, modules: [
        ApiModule(name: "Labels", definitions: [
            ApiService(name: "All", operations: [
                .get(
                    name: "list",
                    path: .relative("/labels"),
                    parameters: [.query("color", .stringEnumValue(type: .reference(typeName: "Color", uuid: colorID), defaultValue: "red"))],
                    response: .array(.reference(typeName: "Label", uuid: labelID)),
                ),
                .post(name: "add", path: .relative("/labels"), request: .reference(typeName: "Label"), response: .reference(typeName: "Mark", uuid: markID)),
                .get(name: "watch", path: .relative("/labels/events"), events: .eventStream { ApiStreamEvent("marked", .reference(typeName: "Mark", uuid: markID)) })
            ], references: [mark])
        ], references: [label])
    ], references: [color]))
}
