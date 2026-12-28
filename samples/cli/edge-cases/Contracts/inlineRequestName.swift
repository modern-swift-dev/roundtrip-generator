import Foundation
import GeneratorModels

extension EdgeCase {
    /// An inline body named like the type that the Swift client nests in every operation.
    static let inlineRequestName = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Work") {
                ApiService(name: "Items") {
                    ApiOperation.post(name: "create", path: .relative("/items"), request: .object("Request") { ApiModelProperty.string("title") })
                }
            }
        },
        // The code of this target does not compile with this name yet.
        targets: .all(except: .express),
        refusals: [.swift: "would declare the type WorkItemsApi.CreateOperation.Request twice"],
    )
}
