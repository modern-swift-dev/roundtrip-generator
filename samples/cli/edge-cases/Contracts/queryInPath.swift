import Foundation
import GeneratorModels

extension EdgeCase {
    /// A relative path with a query. Express and OpenAPI would take it for a part of the path.
    static let queryInPath = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Store") {
                ApiService(name: "Items") {
                    ApiOperation.get(name: "list", path: .relative("/items?kind=new"))
                }
            }
        },
        refusals: .everyTarget("Operation List has a ? in its relative path /items?kind=new; declare a query parameter instead"),
    )
}
