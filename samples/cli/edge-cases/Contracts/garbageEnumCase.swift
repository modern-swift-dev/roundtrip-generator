import Foundation
import GeneratorModels

private let bin = ApiTypeSchema.stringEnum(typeName: "Bin", values: [(name: "paper", rawName: "paper"), (name: "garbage", rawName: "waste")])

extension EdgeCase {
    /// A case with the name of the one that stands for unknown values.
    static let garbageEnumCase = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Shop") {
            ApiService(name: "Items", references: [bin]) {
                ApiOperation.get(name: "get", path: .relative("/item"), response: bin.asRef)
            }
        }
    }, refusals: .everyTarget("Enum Bin declares the reserved garbage case"))
}
