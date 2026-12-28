import Foundation
import GeneratorModels

private let address = ApiTypeSchema.object("Address") { ApiModelProperty.string("street") }
private let status = ApiTypeSchema.stringEnum(typeName: "Status", values: [(name: "active", rawName: "active")])
private let customer = ApiTypeSchema.object("Customer") {
    ApiModelProperty.ref("address", of: address)
    ApiModelProperty.ref("status", of: status)
}

extension EdgeCase {
    /// Types that another package supplies: one in `commonReferences`, one from a referenced module. The contract also has them in
    /// lists of its own, which must not generate them again.
    static let suppliedTypes = EdgeCase(
        ApiPackage(
            name: "Example",
            targetDirUrl: .unused,
            modules: [
                ApiModule(name: "Shop", definitions: [
                    ApiService(name: "Customers", operations: [
                        .post(name: "create", path: .relative("/customers"), request: customer.asRef, response: customer.asRef, acceptableStatuses: [200]),
                        .put(name: "move", path: .relative("/address"), request: address, response: status.asRef, acceptableStatuses: [200])
                    ], references: [customer])
                ], references: [address])
            ],
            referencedModules: [ApiModule(name: "Places", definitions: [], references: [address])],
            references: [status],
            commonReferences: [status],
        ),
        supplier: ApiPackage(name: "Parent", targetDirUrl: .unused, modules: [ApiModule(name: "Places", definitions: [], references: [address])], references: [status]),
        // The harness only generates the package that supplies the types for the Kotlin targets.
        targets: [.kotlin, .android, .spring],
    )
}
