import Foundation
import GeneratorModels

private let bin = ApiTypeSchema.dynamicObject(typeName: "Bin", objectTypes: [("garbage", "waste", .string())])

extension EdgeCase {
    /// A variant with the name of the one that stands for unknown variants.
    static let garbageVariant = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Shop") {
            ApiService(name: "Items", references: [bin]) {
                ApiOperation.get(name: "get", path: .relative("/item"), response: bin.asRef)
            }
        }
    }, refusals: .everyTarget("Dynamic object Bin declares the reserved garbage variant"))
}
