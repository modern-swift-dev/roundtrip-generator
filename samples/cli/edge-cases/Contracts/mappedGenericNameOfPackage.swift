import Foundation
import GeneratorModels

private let page = ApiTypeSchema.object("PagedResults") { ApiModelProperty.string("title") }

extension EdgeCase {
    /// A model of the package named like a generic type of the runtime, which Vapor and the Kotlin targets have in the same place.
    static let mappedGenericNameOfPackage = EdgeCase(
        ApiPackage(
            name: "Example",
            targetDirUrl: .unused,
            modules: [
                ApiModule(name: "Shop", definitions: [
                    ApiService(name: "Orders", operations: [.get(name: "latest", path: .relative("/orders/latest"), response: page.asRef)], references: [])
                ])
            ],
            references: [page],
        ),
        refusals: [
            .kotlin: "more than one type named PagedResults in the package com.example.api",
            .android: "more than one type named PagedResults in the package com.example.api",
            .spring: "more than one type named PagedResults in the package com.example.api",
            .vapor: "Rename the type, operation, service or module of the contract that is named PagedResults"
        ],
    )
}
