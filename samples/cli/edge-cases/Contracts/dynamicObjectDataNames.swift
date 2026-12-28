import Foundation
import GeneratorModels

private let text = ApiTypeSchema.object("Text") { ApiModelProperty.string("text") }
private let extra = ApiTypeSchema.dynamicObject(
    typeName: "ExtraNote",
    objectTypePropertyName: "kind",
    objectDataPropertyName: "extra",
    objectTypes: [("text", "text", text.asRef), ("count", "count", .int32())],
)
private let same = ApiTypeSchema.dynamicObject(
    typeName: "SameNote",
    objectTypePropertyName: "kind",
    objectDataPropertyName: "data",
    alternateObjectDataPropertyName: "data",
    objectTypes: [("text", "text", text.asRef), ("count", "count", .int32())],
    supportGarbage: false,
    extraProperties: [.string("author")],
)

extension EdgeCase {
    /// Dynamic objects that have one name for their data: the default alternate name, and an explicit one.
    static let dynamicObjectDataNames = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Shop") {
            ApiService(name: "Items", references: [text, extra, same]) {
                ApiOperation.post(name: "extra", path: .relative("/extra"), request: extra.asRef, response: extra.asRef)
                ApiOperation.post(name: "same", path: .relative("/same"), request: same.asRef, response: same.asRef)
            }
        }
    })
}
