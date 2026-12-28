import Foundation
import GeneratorModels

private let note = ApiTypeSchema.object("Note", isValueType: false) { ApiModelProperty.string("text") }

extension EdgeCase {
    /// Class models in events, which are not `Sendable`.
    static let classModelEvents = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Notes") {
                ApiService(name: "Notes", references: [note]) {
                    ApiOperation.get(name: "watch", path: .relative("/events"), events: .eventStream { ApiStreamEvent("changed", note.asRef) })
                }
            }
        },
        refusals: [.swift: "responds with the class model Note", .vapor: "whose data type is not Sendable"],
    )
}
