import Foundation
import GeneratorModels

private let progress = ApiTypeSchema.object("Progress") { ApiModelProperty.double("percent") }
private let note = ApiTypeSchema.object("Note") { ApiModelProperty.string("text") }

extension EdgeCase {
    /// Stream events and channel messages named like the types of their data, and like types the generated code uses.
    static let eventNames = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Live") {
                ApiService(name: "Feeds", references: [progress, note]) {
                    ApiOperation.get(name: "watch", path: .relative("/feeds/events"), events: .eventStream {
                        ApiStreamEvent("progress", progress.asRef)
                        ApiStreamEvent("string", .string())
                        ApiStreamEvent("list", .array(progress.asRef))
                        ApiStreamEvent("json")
                        ApiStreamEvent("serializable")
                    })
                    ApiOperation.webSocket(
                        name: "chat",
                        path: .relative("/feeds/chat"),
                        clientMessages: [ApiChannelMessage("note", note.asRef)],
                        serverMessages: [ApiChannelMessage("note", note.asRef), ApiChannelMessage("serial_name", .string(), propertyName: "serialName")],
                    )
                }
            }
        },
        kotlinFeatures: [.mocks],
    )
}
