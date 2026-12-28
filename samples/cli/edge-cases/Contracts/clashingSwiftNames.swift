import Foundation
import GeneratorModels

private let ordersItem = ApiTypeSchema.object("OrdersItem") {
    ApiModelProperty.string("name")
}

private let item = ApiTypeSchema.object("Item") {
    ApiModelProperty.int("count")
}

extension EdgeCase {
    /// A shared model and a service's model that get the same Swift name in the framework of the Kotlin Multiplatform client.
    static let clashingSwiftNames = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Shop", references: [ordersItem]) {
                ApiService(name: "Orders", references: [item]) {
                    ApiOperation.get(name: "get", path: .relative("/item"), response: item.asRef)
                    ApiOperation.get(name: "getShared", path: .relative("/shared"), response: ordersItem.asRef)
                }
            }
        },
        refusals: [
            .kotlin: "com.example.api.shop.shared.OrdersItem and com.example.api.shop.orders.models.Item would both have the Swift name ShopOrdersItem",
            .vapor: "Duplicate generated Swift Vapor file paths"
        ],
    )
}
