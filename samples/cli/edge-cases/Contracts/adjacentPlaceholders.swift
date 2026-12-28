import Foundation
import GeneratorModels

extension EdgeCase {
    /// No server can tell where the first of two placeholders ends.
    static let adjacentPlaceholders = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Store") {
                ApiService(name: "Items") {
                    ApiOperation.get(name: "list", path: .relative("/items/{kind}{id}"), parameters: [.path("kind", .string()), .path("id", .string())])
                }
            }
        },
        refusals: .everyTarget("has two placeholders without text between them"),
    )
}
