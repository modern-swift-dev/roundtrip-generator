import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST

// ☠️☠️☠️ This is generated code, modify at your own risk
// sourcery: AutoMockable
public protocol ShowcaseWebSocketsApiAsyncAwaitProtocol: Sendable {
    func chat(
        request: ShowcaseWebSocketsApi.ChatOperation.Request
    ) async throws -> MessageChannel<ShowcaseWebSocketsApi.ChatOperation.ClientMessage, ShowcaseWebSocketsApi.ChatOperation.ServerMessage>
}

// ☠️☠️☠️ This is generated code, modify at your own risk
public final class ShowcaseWebSocketsApi: ShowcaseWebSocketsApiAsyncAwaitProtocol, Sendable {
    private let client: any RestClientProtocol
    private let incomingMessageBufferSize: Int
    /// - parameter client: The client that opens the requests and message channels
    /// - parameter incomingMessageBufferSize: How many server messages each message channel buffers until
    ///   they are iterated. A channel whose buffer overflows closes with `1008`.
    public init(client: any RestClientProtocol, incomingMessageBufferSize: Int = 64) {
        precondition(incomingMessageBufferSize > 0, "The incoming message buffer size must be positive")
        self.client = client
        self.incomingMessageBufferSize = incomingMessageBufferSize
    }
    public func chat(request: ChatOperation.Request) async throws -> MessageChannel<ChatOperation.ClientMessage, ChatOperation.ServerMessage> {
        var adaptedRequest = request
        if adaptedRequest.apiKey.isEmpty {
            adaptedRequest.apiKey = try await client.requireApiKey()
        }
        let connection = try await client.webSocket(request: adaptedRequest)
        return MessageChannel(connection: connection, client: client, incomingBufferSize: incomingMessageBufferSize)
    }
}