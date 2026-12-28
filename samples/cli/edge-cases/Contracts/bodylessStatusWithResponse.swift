import Foundation
import GeneratorModels

private let item = ApiTypeSchema.object("Item") { ApiModelProperty.string("name") }

extension EdgeCase {
    /// A typed response with an explicit status that has no body. The servers and OpenAPI document that status without
    /// a body, and the Swift client tolerates it; the other clients cannot return a value for it.
    static let bodylessStatusWithResponse = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Shop") {
                ApiService(name: "Items", references: [item]) {
                    ApiOperation.post(name: "create", path: .relative("/items"), request: item.asRef, response: item.asRef, acceptableStatuses: [200, 204])
                }
            }
        },
        refusals: [.kotlin: "bodyless HTTP status 204", .android: "bodyless HTTP status 204", .typescript: "204"],
    )
}
