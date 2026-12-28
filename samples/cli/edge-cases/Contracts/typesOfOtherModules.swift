import Foundation
import GeneratorModels

private let address = ApiTypeSchema.object("Address") { ApiModelProperty.string("street") }
private let shipment = ApiTypeSchema.object("Shipment") { ApiModelProperty.ref("target", of: address) }

extension EdgeCase {
    /// An operation that uses the types of another module and of one of its services. The Swift client nests the types in
    /// their module and service, and refuses this.
    static let typesOfOtherModules = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused, modules: [
        ApiModule(name: "Users", definitions: [
            ApiService(name: "Profiles", operations: [.get(name: "address", path: .relative("/address"), response: address.asRef)], references: [shipment])
        ], references: [address]),
        ApiModule(name: "Shop", definitions: [
            ApiService(name: "Orders", operations: [.post(name: "ship", path: .relative("/shipments"), request: shipment.asRef, response: address.asRef)])
        ])
    ]), refusals: [.swift: "missing reference Shipment"])
}
