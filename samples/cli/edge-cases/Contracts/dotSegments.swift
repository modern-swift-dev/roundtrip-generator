import Foundation
import GeneratorModels

extension EdgeCase {
    /// URLs resolve dot segments, so no request would have this path.
    static let dotSegments = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Store") {
                ApiService(name: "Items") {
                    ApiOperation.get(name: "list", path: .relative("/items/../users"))
                }
            }
        },
        refusals: .everyTarget("has a segment .. in its path /items/../users"),
    )
}
