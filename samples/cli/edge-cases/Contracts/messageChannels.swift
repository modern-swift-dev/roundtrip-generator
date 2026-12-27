import Foundation
import GeneratorModels

private let draft = ApiTypeSchema.object("ChatDraft") { ApiModelProperty.string("text") }
private let message = ApiTypeSchema.object("ChatMessage") {
    ApiModelProperty.string("author")
    ApiModelProperty.string("text")
}

extension EdgeCase {
    /// A message channel with parameters, and messages with and without data in both directions.
    static let messageChannels = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Chat") {
                ApiService(name: "Rooms", references: [draft, message]) {
                    // TanStack Query helpers do not compile for a contract without ordinary operations yet.
                    ApiOperation.get(name: "history", path: .relative("/rooms/{room_id}/messages"), parameters: [
                        .path("room_id", .string(), propertyName: "roomId")
                    ], response: .array(message.asRef))
                    ApiOperation.webSocket(
                        name: "join",
                        path: .relative("/rooms/{room_id}/chat"),
                        security: .secured,
                        parameters: [.path("room_id", .string(), propertyName: "roomId"), .query("nickname", .string()).optional],
                        clientMessages: [ApiChannelMessage("say", draft.asRef), ApiChannelMessage("stop_typing", propertyName: "stopTyping")],
                        serverMessages: [ApiChannelMessage("message", message.asRef), ApiChannelMessage("room_closing", propertyName: "roomClosing")],
                    )
                }
            }
        },
        kotlinFeatures: [.koinModule, .mocks],
    )
}
