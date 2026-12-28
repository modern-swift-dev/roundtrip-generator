import Foundation
import GeneratorModels

extension EdgeCase {
    /// A message channel and an ordinary `GET` with the same path.
    static let channelSharingPath = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Chat") {
                ApiService(name: "Rooms") {
                    ApiOperation.get(name: "history", path: .relative("/rooms"), response: .array(.string()))
                    ApiOperation.webSocket(
                        name: "join",
                        path: .relative("/rooms"),
                        clientMessages: [ApiChannelMessage("ping")],
                        serverMessages: [ApiChannelMessage("pong")],
                    )
                }
            }
        },
        // Vapor has one route per method and path, and OpenAPI one operation.
        refusals: [.vapor: "Duplicate generated Swift Vapor routes", .openapi: "A message channel and another operation both have"],
    )
}
