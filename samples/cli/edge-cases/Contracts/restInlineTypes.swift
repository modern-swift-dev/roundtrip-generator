import Foundation
import GeneratorModels

private let status = ApiTypeSchema.stringEnum(typeName: "Status", values: [(name: "open", rawName: "open"), (name: "onHold", rawName: "on-hold")])
private let rank = ApiTypeSchema.intEnum(typeName: "Rank", values: [(name: "low", rawValue: 1), (name: "high", rawValue: 10)])
private let size = ApiTypeSchema.object("Size") {
    ApiModelProperty.int32("width")
    ApiModelProperty.object("unit", of: .stringEnum(typeName: "Unit", values: [(name: "metre", rawName: "m"), (name: "foot", rawName: "ft")]))
}

private let tag = ApiTypeSchema.stringEnum(typeName: "Tag", values: [(name: "red", rawName: "red"), (name: "blue", rawName: "blue")])
private let level = ApiTypeSchema.intEnum(typeName: "Level", values: [(name: "one", rawValue: 1), (name: "two", rawValue: 2)])
private let step = ApiTypeSchema.object("Step") { ApiModelProperty.string("title") }
private let room = ApiTypeSchema.object("Room") { ApiModelProperty.string("floor") }

private let project = ApiTypeSchema.object("Project") {
    ApiModelProperty.string("name")
    ApiModelProperty.object("status", of: status)
    ApiModelProperty.object("rank", of: rank).optional
    ApiModelProperty.object("size", of: size)
    ApiModelProperty.object("tags", of: .array(tag))
    ApiModelProperty.object("levels", of: .array(level)).optional
    ApiModelProperty.object("steps", of: .array(step))
    ApiModelProperty.object("rooms", of: .keyedByString(room))
}

extension EdgeCase {
    /// A REST resource whose model declares its enums and objects inline.
    static let restInlineTypes = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiRestResourceGroup(name: "Admin", resources: [ApiRestResource(dataType: project)]).module()
        },
        kotlinFeatures: [.koinModule, .mocks],
    )
}
