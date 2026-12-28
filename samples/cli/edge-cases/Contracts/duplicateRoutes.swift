import Foundation
import GeneratorModels

extension EdgeCase {
    /// Two operations that only name their placeholder differently answer the same requests.
    static let duplicateRoutes = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Store") {
                ApiService(name: "Items") {
                    ApiOperation.get(name: "get", path: .relative("/items/{id}"), parameters: [.path("id", .string())])
                    ApiOperation.get(name: "find", path: .relative("/items/{name}"), parameters: [.path("name", .string())])
                }
            }
        },
        refusals: .everyTarget("Operations Store.Items.Get and Store.Items.Find have the same route"),
    )
}
