import Foundation
import GeneratorModels

private func model(_ name: String) -> ApiTypeSchema {
    .object(name) { ApiModelProperty.date("created_at") }
}

private let input = model("WorkItemsMoveInput")
private let handler = model("WorkItemsMoveHandler")
private let handlers = model("GeneratedHandlers")
private let validated = model("ValidatedWorkItemsMoveInput")

extension EdgeCase {
    /// Models named like the types that the Express server generates for an operation.
    static let operationTypeNames = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Work") {
            ApiService(name: "Items", references: [input, handler, handlers, validated]) {
                ApiOperation.post(
                    name: "move",
                    path: .relative("/items/{id}/moves"),
                    parameters: [.path("id", .int64())],
                    request: input.asRef,
                    response: handler.asRef,
                    acceptableStatuses: [200],
                )
                ApiOperation.get(name: "list", path: .relative("/handlers"), response: .array(handlers.asRef))
                ApiOperation.get(name: "check", path: .relative("/checks"), response: validated.asRef)
            }
        }
    })
}
