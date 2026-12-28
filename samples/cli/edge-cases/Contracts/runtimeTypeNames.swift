import Foundation
import GeneratorModels

private let error = ApiTypeSchema.object("ApiError") { ApiModelProperty.string("title") }

extension EdgeCase {
    /// A model of the package named like a type of the runtime, which the Kotlin clients have in the same package.
    static let runtimeTypeNames = EdgeCase(
        ApiPackage(
            name: "Example",
            targetDirUrl: .unused,
            modules: [
                ApiModule(name: "Errors", definitions: [
                    ApiService(name: "Reports", operations: [.get(name: "latest", path: .relative("/errors/latest"), response: error.asRef)], references: [])
                ])
            ],
            references: [error],
        ),
        // The Swift client does not qualify the names it uses yet.
        targets: .all(except: .swift),
        refusals: [
            .kotlin: "more than one type named ApiError in the package com.example.api",
            .android: "more than one type named ApiError in the package com.example.api"
        ],
    )
}
