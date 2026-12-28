import Foundation
import GeneratorModels

/// Types that the generated code, its runtime, Kotlin or a framework has too.
private let names = [
    "ApiError", "ApiResponse", "HttpStatus", "List", "Map", "MediaType", "MessageChannel", "Request", "RequestBody", "ResponseEntity", "Service",
    "Unit"
]

/// Models with these names whose properties use some of the hidden types.
private func models() -> [ApiTypeSchema] {
    names.map { name in
        ApiTypeSchema.object(name) {
            ApiModelProperty.string("title")
            ApiModelProperty.array("tags", of: .string())
            ApiModelProperty.keyedByString("labels", valueType: .string()).optional
        }
    }
}

private func service(_ name: String, using models: [ApiTypeSchema], references: [ApiTypeSchema] = []) -> ApiService {
    let operations = zip(names, models).flatMap { modelName, model in
        [
            ApiOperation.put(
                name: "put\(modelName)", path: .relative("/\(name)/\(modelName)"), request: model.asRef, response: .array(model.asRef), acceptableStatuses: [200],
            ),
            ApiOperation.delete(name: "delete\(modelName)", path: .relative("/\(name)/\(modelName)"))
        ]
    }
    return ApiService(name: name, operations: operations, references: references)
}

private let packageModels = models()
private let moduleModels = models()
private let serviceModels = models()

extension EdgeCase {
    /// Models named like common types, at the level of the package, a module and a service.
    static let commonTypeNames = EdgeCase(
        ApiPackage(
            name: "Example",
            targetDirUrl: .unused,
            modules: [
                ApiModule(
                    name: "Names",
                    definitions: [
                        service("ofPackage", using: packageModels),
                        service("ofModule", using: moduleModels),
                        service("ofService", using: serviceModels, references: serviceModels)
                    ],
                    references: moduleModels,
                )
            ],
            references: packageModels,
        ),
        // The runtime of the Kotlin clients has some of these types; without one of their own they can be at package level.
        refusals: [
            // The protocol of the service `ofService` and its model `Service`.
            .vapor: "would declare the type NamesOfServiceService twice",
            .typescript: "has duplicate generated type names",
            .express: "type name collision"
        ],
        kotlinFeatures: [.mocks, .sharedRuntime],
    )
}
