import Foundation
import GeneratorModels

private let color = ApiTypeSchema.stringEnum(typeName: "Color", values: [(name: "red", rawName: "red"), (name: "blue", rawName: "blue")])
private let theme = ApiTypeSchema.object("Theme") {
    ApiModelProperty.object("text", of: color)
    ApiModelProperty.object("background", of: color).optional
    ApiModelProperty.object("accents", of: .array(color))
}

extension EdgeCase {
    /// One inline type that several properties of an object use.
    static let repeatedInlineTypes = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Design") {
                ApiService(name: "Themes", references: [theme]) {
                    ApiOperation.post(name: "create", path: .relative("/themes"), request: theme.asRef, response: theme.asRef)
                }
            }
        },
        refusals: [.swift: "Object Type named Theme has type duplication", .vapor: "Object Type named Theme has type duplication"],
    )
}
