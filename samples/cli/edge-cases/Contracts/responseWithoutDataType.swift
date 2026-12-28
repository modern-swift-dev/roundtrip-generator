import Foundation
import GeneratorModels

extension EdgeCase {
    /// A JSON response without a data type.
    static let responseWithoutDataType = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Shop") {
            ApiService(name: "Items") {
                ApiOperation.get(name: "get", path: .relative("/item")).adaptingResponse { _ in .string() }.adaptingResponse { _ in nil }
            }
        }
    }, refusals: .everyTarget("Operation Get has a typed response without a data type"))
}
