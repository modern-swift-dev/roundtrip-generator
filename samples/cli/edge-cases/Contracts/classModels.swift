import Foundation
import GeneratorModels

private let draft = ApiTypeSchema.object("Draft", isValueType: false) { ApiModelProperty.string("text") }
private let folder = ApiTypeSchema.object("Folder") { ApiModelProperty.array("drafts", of: draft.asRef) }
private let note = ApiTypeSchema.object("Note", protocols: ["@unchecked Sendable"], isValueType: false) { ApiModelProperty.string("text") }
private let notebook = ApiTypeSchema.object("Notebook") { ApiModelProperty.array("notes", of: note.asRef) }

extension EdgeCase {
    /// Class models in requests, and in every kind of response when they are declared safe to share.
    static let classModels = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Notes") {
            ApiService(name: "Notes", references: [draft, folder, note, notebook]) {
                ApiOperation.post(name: "submit", path: .relative("/drafts"), request: draft.asRef)
                ApiOperation.put(name: "replace", path: .relative("/folders"), request: folder.asRef)
                ApiOperation.get(name: "get", path: .relative("/note"), response: note.asRef)
                ApiOperation.get(name: "open", path: .relative("/notebook"), response: notebook.asRef)
                ApiOperation.get(name: "list", path: .relative("/notes"), response: .genericReference(typeName: "PagedResults", genericTypes: [note.asRef]))
                ApiOperation.get(name: "watch", path: .relative("/events"), events: .eventStream { ApiStreamEvent("changed", note.asRef) })
                ApiOperation.webSocket(
                    name: "join",
                    path: .relative("/channel"),
                    clientMessages: [ApiChannelMessage("edit", note.asRef)],
                    serverMessages: [ApiChannelMessage("edited", notebook.asRef)],
                )
            }
        }
    })
}
