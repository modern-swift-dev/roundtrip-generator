import Foundation
import GeneratorModels

extension EdgeCase {
    /// An operation that refers to a model by an identifier that no declared model has.
    static let unregisteredIdentifier = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Shop") {
            ApiService(name: "Customers") {
                ApiOperation.get(name: "get", path: .relative("/customer"), response: .reference(typeName: "Customer", uuid: UUID()))
            }
        }
    }, refusals: Dictionary(uniqueKeysWithValues: Target.allCases.map { ($0, "Operation Shop.Customers.Get: missing reference Customer") }))
}
