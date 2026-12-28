import Foundation
import GeneratorModels

extension EdgeCase {
    /// A path with an empty segment.
    static let emptyPathSegment = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Shop") {
            ApiService(name: "Items") { ApiOperation.get(name: "get", path: .relative("/items//parts")) }
        }
    }, refusals: .everyTarget("Operation Get has an empty segment in its path /items//parts"))
}
