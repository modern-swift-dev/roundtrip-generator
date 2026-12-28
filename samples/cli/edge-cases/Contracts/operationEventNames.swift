import Foundation
import GeneratorModels

private let event = ApiTypeSchema.object("WorkItemsWatchEvent") { ApiModelProperty.string("title") }

extension EdgeCase {
    /// A model named like the event type that the TypeScript targets generate for an operation.
    static let operationEventNames = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Work") {
                ApiService(name: "Items", references: [event]) {
                    ApiOperation.get(name: "watch", path: .relative("/items/events"), events: .eventStream { ApiStreamEvent("changed", event.asRef) })
                }
            }
        },
        refusals: [.typescript: "exports WorkItemsWatchEvent from both models.ts and operations.ts"],
    )
}
