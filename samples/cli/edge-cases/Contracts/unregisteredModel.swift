import Foundation
import GeneratorModels

private let address = ApiTypeSchema.object("Address") { ApiModelProperty.string("street") }
private let customer = ApiTypeSchema.object("Customer") { ApiModelProperty.array("addresses", of: address.asRef) }

extension EdgeCase {
    /// A model that refers to a model in no `references` list.
    static let unregisteredModel = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Shop") {
            ApiService(name: "Customers", references: [customer]) {
                ApiOperation.get(name: "get", path: .relative("/customer"), response: customer.asRef)
            }
        }
    }, refusals: Dictionary(uniqueKeysWithValues: Target.allCases.map { ($0, "Model Customer, property addresses: missing reference Address") }))
}
