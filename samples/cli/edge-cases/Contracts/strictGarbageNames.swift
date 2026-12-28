import Foundation
import GeneratorModels

private let bin = ApiTypeSchema.stringEnum(typeName: "Bin", values: [(name: "garbage", rawName: "__garbage__")], supportGarbage: false)
private let collection = ApiTypeSchema.dynamicObject(
    typeName: "Collection",
    objectTypes: [("garbage", "__garbage__", bin.asRef)],
    supportGarbage: false,
)

extension EdgeCase {
    /// An enum and a dynamic object that do not tolerate unknown values can use the reserved names.
    static let strictGarbageNames = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Shop") {
            ApiService(name: "Items", references: [bin, collection]) {
                ApiOperation.post(name: "collect", path: .relative("/item"), request: collection.asRef, response: collection.asRef)
            }
        }
    })
}
