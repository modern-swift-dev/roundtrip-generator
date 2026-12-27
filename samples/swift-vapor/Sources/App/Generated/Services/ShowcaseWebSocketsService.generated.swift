// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public protocol ShowcaseWebSocketsService: Sendable {
    func chat(_ request: ShowcaseWebSocketsChatOperationRequest, messages: AsyncThrowingStream<ShowcaseWebSocketsChatOperationClientMessage, any Error>) async throws -> AsyncThrowingStream<ShowcaseWebSocketsChatOperationServerMessage, any Error>
}

public struct NotImplementedShowcaseWebSocketsService: ShowcaseWebSocketsService {
    public init() {
    }
    public func chat(_: ShowcaseWebSocketsChatOperationRequest, messages _: AsyncThrowingStream<ShowcaseWebSocketsChatOperationClientMessage, any Error>) async throws -> AsyncThrowingStream<ShowcaseWebSocketsChatOperationServerMessage, any Error> {
        throw Abort(.notImplemented)
    }
}
