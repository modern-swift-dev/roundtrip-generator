import Foundation
import GeneratorModels

extension EdgeCase {
    /// Channel messages whose names only differ in punctuation, and have different property names.
    static let punctuatedMessages = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Live") {
            ApiService(name: "Votes") {
                ApiOperation.webSocket(
                    name: "vote",
                    path: .relative("/votes"),
                    clientMessages: [ApiChannelMessage("+1", propertyName: "up"), ApiChannelMessage("-1", propertyName: "down")],
                    serverMessages: [ApiChannelMessage("a.b", propertyName: "first"), ApiChannelMessage("a-b", propertyName: "second")],
                )
            }
        }
    })
}
