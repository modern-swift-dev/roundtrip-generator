import Foundation
import GeneratorModels

private let line = ApiTypeSchema.object("Line") {
    ApiModelProperty.object("start", of: .object("Point") { ApiModelProperty.int32("x") })
    ApiModelProperty.object("end", of: .object("Point") { ApiModelProperty.double("y") })
}

private let kotlinError = "model Line has different inline types with the same name: [\"Point\"]"
private let swiftError = "Object Type named Line has type duplication"

extension EdgeCase {
    /// Two different inline types with one name in one object.
    static let clashingInlineTypes = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Drawing") {
                ApiService(name: "Lines", references: [line]) {
                    ApiOperation.get(name: "get", path: .relative("/line"), response: line.asRef)
                }
            }
        },
        refusals: [
            .kotlin: kotlinError,
            .android: kotlinError,
            .spring: kotlinError,
            .swift: swiftError,
            .vapor: swiftError,
            .typescript: "has duplicate generated type names",
            .express: "type name collision for Point",
            .openapi: "would both be the OpenAPI component Point"
        ],
    )
}
