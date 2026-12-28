import Foundation
import GeneratorModels

private let names = [(name: "owner", rawName: "owner"), (name: "companion", rawName: "companion"), (name: "serializer", rawName: "serializer")]
private let role = ApiTypeSchema.stringEnum(typeName: "Role", values: names)
private let openRole = ApiTypeSchema.stringEnum(typeName: "OpenRole", values: names, supportGarbage: true)
private let level = ApiTypeSchema.intEnum(typeName: "Level", values: [(name: "companion", rawValue: 1), (name: "serializer", rawValue: 2)])
private let pet = ApiTypeSchema.object("Pet") { ApiModelProperty.string("name") }
private let friend = ApiTypeSchema.dynamicObject(
    typeName: "Friend",
    objectTypePropertyName: "kind",
    objectTypes: [
        (objectTypeName: "companion", objectTypeRawName: "companion", objectType: pet.asRef),
        (objectTypeName: "serializer", objectTypeRawName: "serializer", objectType: pet.asRef)
    ],
)
private let member = ApiTypeSchema.object("Member") {
    ApiModelProperty.object("role", of: .stringEnum(typeName: "Kind", values: names, initialValue: "companion"))
    ApiModelProperty.ref("openRole", of: openRole)
    ApiModelProperty.ref("level", of: level)
    ApiModelProperty.ref("friend", of: friend)
}

extension EdgeCase {
    /// Enum values, variants, events and messages named like the companion object and the serializer of Kotlin types.
    static let memberNames = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Teams") {
                ApiService(name: "Members", references: [role, openRole, level, pet, friend, member]) {
                    ApiOperation.post(
                        name: "add",
                        path: .relative("/members"),
                        parameters: [.query("role", .stringEnumValue(type: role)), .query("level", .intEnumValue(type: level))],
                        request: member.asRef,
                        response: member.asRef,
                    )
                    ApiOperation.get(name: "watch", path: .relative("/members/events"), events: .eventStream {
                        ApiStreamEvent("companion", pet.asRef)
                        ApiStreamEvent("serializer")
                    })
                    ApiOperation.webSocket(
                        name: "chat",
                        path: .relative("/members/chat"),
                        clientMessages: [ApiChannelMessage("companion", pet.asRef), ApiChannelMessage("serializer")],
                        serverMessages: [ApiChannelMessage("companion"), ApiChannelMessage("serializer", pet.asRef)],
                    )
                }
            }
        },
        kotlinFeatures: [.mocks],
    )
}
