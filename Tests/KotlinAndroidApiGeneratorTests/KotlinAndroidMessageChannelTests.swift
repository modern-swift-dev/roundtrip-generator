import Foundation
import GeneratorModels
import KotlinAndroidApiGenerator
import Testing

struct KotlinAndroidMessageChannelTests {
    private func chat(serverMessages: [ApiChannelMessage]) -> ApiOperation {
        ApiOperation.webSocket(
            name: "chat",
            path: .relative("/chat"),
            security: .unsecured,
            clientMessages: [ApiChannelMessage("say")],
            serverMessages: serverMessages,
        )
    }

    private func package(chat: ApiOperation) -> ApiPackage {
        let status = ApiOperation.get(name: "status", path: .relative("/status"), security: .unsecured)
        return ApiPackage(name: "Channels", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "Live", definitions: [ApiService(name: "Rooms", operations: [status, chat])])
        ])
    }

    @Test func `rejects message channels as unsupported`() {
        let package = package(chat: chat(serverMessages: [ApiChannelMessage("message")]))
        #expect(throws: ApiMessageChannelError.unsupported(operationName: "Chat", target: .androidClient)) {
            try KotlinAndroidApiPackageGenerator(package: package).generatedFiles()
        }
    }

    @Test func `validates message channels before generation`() {
        let package = package(chat: chat(serverMessages: []))
        #expect(throws: ApiMessageChannelError.invalid(operationName: "Chat", violation: .noMessages(.server))) {
            try KotlinAndroidApiPackageGenerator(package: package).generatedFiles()
        }
    }

    @Test func `ignores backend only message channels`() {
        let package = package(chat: chat(serverMessages: [ApiChannelMessage("message")]).backendOnly())
        #expect(throws: Never.self) {
            try KotlinAndroidApiPackageGenerator(package: package).generatedFiles()
        }
    }
}
