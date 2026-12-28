import Foundation
import GeneratorModels

private let note = ApiTypeSchema.object("Note", isValueType: false) { ApiModelProperty.string("text") }
private let notebook = ApiTypeSchema.object("Notebook") { ApiModelProperty.array("notes", of: note.asRef) }

extension EdgeCase {
    /// Class models in JSON responses, which are not `Sendable`.
    static let classModelResponses = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Notes") {
                ApiService(name: "Notes", references: [note, notebook]) {
                    ApiOperation.get(name: "get", path: .relative("/note"), response: note.asRef)
                    ApiOperation.get(name: "open", path: .relative("/notebook"), response: notebook.asRef)
                    ApiOperation.get(name: "list", path: .relative("/notes"), response: .genericReference(typeName: "PagedResults", genericTypes: [note.asRef]))
                }
            }
        },
        refusals: [.swift: "responds with the class model Note"],
    )
}
