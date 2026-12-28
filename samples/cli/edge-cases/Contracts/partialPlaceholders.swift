import Foundation
import GeneratorModels

private let id = ApiParameter.path("id", .string())

extension EdgeCase {
    /// Placeholders with text around them in their segment.
    static let partialPlaceholders = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Store") {
                ApiService(name: "Items") {
                    ApiOperation.get(name: "get", path: .relative("/items/{id}"), parameters: [id])
                    ApiOperation.get(name: "download", path: .relative("/items/{id}.json"), parameters: [id])
                    ApiOperation.get(name: "cancel", path: .relative("/items/{id}:cancel"), parameters: [id])
                    ApiOperation.get(name: "range", path: .relative("/ranges/{low}..{high}"), parameters: [.path("low", .int()), .path("high", .int())])
                }
            }
        },
        refusals: [.vapor: "operation Store.Items.Download has a placeholder that is only a part of a segment"],
    )
}
