import Foundation
import GeneratorModels

private let shared = ApiTypeSchema.object("Money") { ApiModelProperty.string("amount") }
private let own = ApiTypeSchema.object("Money") { ApiModelProperty.int32("cents") }

extension EdgeCase {
    /// A model with the name of one that another package supplies, both in one service.
    static let hiddenPackageType = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused, modules: [
            ApiModule(name: "Shop", definitions: [
                ApiService(name: "Items", operations: [
                    .get(name: "total", path: .relative("/total"), response: shared.asRef),
                    .get(name: "price", path: .relative("/price"), response: own.asRef)
                ], references: [own])
            ])
        ], commonReferences: [shared]),
        // Only the Swift client has this rule. The other targets would need the package that supplies the model.
        targets: [],
        refusals: [.swift: "The type Money of another package cannot be used in the generated Swift code, because ShopItemsApi.Money hides it"],
    )
}
