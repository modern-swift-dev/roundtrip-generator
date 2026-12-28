import Foundation
import GeneratorModels

private let item = ApiTypeSchema.object("Item") { ApiModelProperty.string("name") }

extension EdgeCase {
    /// A module and a service of another module whose names read the same: `ShopItems` and `Shop` `Items`.
    static let clashingModuleNames = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "ShopItems", references: [item]) {
            ApiService(name: "Lists") {
                ApiOperation.get(name: "list", path: .relative("/lists"), response: .array(item.asRef))
            }
        }
        ApiModule(name: "Shop") {
            ApiService(name: "Items") {
                ApiOperation.get(name: "count", path: .relative("/items/count"), response: .int())
            }
        }
    }, refusals: [.swift: "would declare the type ShopItemsApi twice"])
}
