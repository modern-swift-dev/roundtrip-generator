import Foundation
import GeneratorModels

private let categoryID = UUID()
private let categoryReference = ApiTypeSchema.reference(typeName: "Category", uuid: categoryID)
private let kind = ApiTypeSchema.stringEnum(typeName: "Kind", values: [(name: "main", rawName: "main"), (name: "other", rawName: "other")], initialValue: "main")

/// Leads back to itself in an array and in a map.
private let category = ApiTypeSchema.object(typeName: "Category", properties: [
    .string("name"),
    .object("kind", of: kind.asRef),
    .array("children", of: categoryReference),
    .object("related", of: .keyedByString(categoryReference)).optional
], uuid: categoryID)

private let threadID = UUID()

/// Leads back to itself through another model.
private let message = ApiTypeSchema.object("Message") {
    ApiModelProperty.string("text")
    ApiModelProperty.array("replies", of: .reference(typeName: "Discussion", uuid: threadID))
}

private let discussion = ApiTypeSchema.object(typeName: "Discussion", properties: [.string("title"), .array("messages", of: message.asRef)], uuid: threadID)

private let blockID = UUID()
private let paragraph = ApiTypeSchema.object("Paragraph", protocols: ["Identifiable", "Hashable"]) {
    ApiModelProperty.string("id")
    ApiModelProperty.string("text")
}

private let group = ApiTypeSchema.object("Group", protocols: ["Identifiable", "Hashable"]) {
    ApiModelProperty.string("id")
    ApiModelProperty.array("blocks", of: .reference(typeName: "Block", uuid: blockID))
}

/// A dynamic object that leads back to itself through a payload.
private let block = ApiTypeSchema.dynamicObject(
    typeName: "Block",
    objectTypePropertyName: "type",
    objectDataPropertyName: "data",
    objectTypes: [
        (objectTypeName: "paragraph", objectTypeRawName: "paragraph", objectType: paragraph.asRef),
        (objectTypeName: "group", objectTypeRawName: "group", objectType: group.asRef)
    ],
    uuid: blockID,
)

private let employeeID = UUID()

/// Swift classes can hold a value of their own type.
private let employee = ApiTypeSchema.object(typeName: "Employee", properties: [
    .string("name"),
    .object("manager", of: .reference(typeName: "Employee", uuid: employeeID)).optional
], protocols: ["@unchecked Sendable"], isValueType: false, uuid: employeeID)

extension EdgeCase {
    /// Models that refer to themselves, directly or through another model.
    static let recursiveModels = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused, modules: [
        ApiModule(name: "Pages", definitions: [
            ApiService(name: "Blocks", operations: [
                .get(name: "list", path: .relative("/blocks"), response: .array(block.asRef)),
                .post(name: "add", path: .relative("/blocks"), request: block.asRef, response: group.asRef),
                .get(name: "watch", path: .relative("/blocks/events"), events: .eventStream { ApiStreamEvent("changed", block.asRef) }),
                .webSocket(
                    name: "edit",
                    path: .relative("/blocks/channel"),
                    clientMessages: [ApiChannelMessage("block", .reference(typeName: "Block", uuid: blockID))],
                    serverMessages: [ApiChannelMessage("group", group.asRef)],
                )
            ], references: [paragraph, group, block]),
            ApiService(name: "Discussions", operations: [
                .get(name: "open", path: .relative("/discussion"), response: discussion.asRef),
                .post(name: "reply", path: .relative("/messages"), request: message.asRef, response: message.asRef),
                .get(name: "employee", path: .relative("/employee"), response: employee.asRef)
            ], references: [message, discussion, employee])
        ]),
        ApiRestResourceGroup(name: "Admin", resources: [ApiRestResource(dataType: category)]).module()
    ], references: [kind]))
}
