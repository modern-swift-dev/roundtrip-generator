import App
import Foundation
import Vapor

/// The showcase chat, served the same way by every sample server.
///
/// - `say` with text answers `accepted`, then broadcasts the `message`.
/// - `say` with blank text answers `rejected`.
/// - `say` with `/close` sends `room_closing` and finishes, which closes the channel with `1000`.
/// - `typing` answers `member_typing`.
struct ShowcaseWebSocketsSampleService: ShowcaseWebSocketsService {
    typealias ServerMessage = ShowcaseWebSocketsChatOperationServerMessage

    /// Called with each request before the channel opens.
    let onRequest: @Sendable (ShowcaseWebSocketsChatOperationRequest) -> Void
    /// Called when the channel cancelled the server messages.
    let onCancel: @Sendable () -> Void

    func chat(
        _ request: ShowcaseWebSocketsChatOperationRequest,
        messages: AsyncThrowingStream<ShowcaseWebSocketsChatOperationClientMessage, any Error>,
    ) async throws -> AsyncThrowingStream<ServerMessage, any Error> {
        onRequest(request)
        let author = request.nickname ?? "anonymous"
        let (stream, continuation) = AsyncThrowingStream.makeStream(of: ServerMessage.self)
        let room = Task {
            do {
                for try await message in messages {
                    switch message {
                        case let .say(draft) where draft.text == "/close":
                            continuation.yield(.roomClosing)
                            continuation.finish()
                            return
                        case let .say(draft) where draft.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty:
                            continuation.yield(.rejected(ShowcaseWebSocketsChatRejection(requestId: draft.requestId, reason: "Text is blank")))
                        case let .say(draft):
                            let messageId = UUID().uuidString
                            continuation.yield(.accepted(ShowcaseWebSocketsChatReceipt(requestId: draft.requestId, messageId: messageId)))
                            continuation.yield(.message(ShowcaseWebSocketsChatMessage(messageId: messageId, author: author, text: draft.text, sentAt: Date())))
                        case .typing:
                            continuation.yield(.memberTyping(ShowcaseWebSocketsChatMember(nickname: author)))
                    }
                }
                continuation.finish()
            } catch {
                continuation.finish(throwing: error)
            }
        }
        continuation.onTermination = { termination in
            room.cancel()
            if case .cancelled = termination {
                onCancel()
            }
        }
        return stream
    }
}

/// Accepts only `Authorization: Bearer sample` on secured operations.
struct SampleSecurityMiddleware: GeneratedSecurityMiddleware {
    func requireAuthorization(_ request: GeneratedSecurityRequest) async throws {
        guard request.headers["authorization"] == "Bearer sample" else {
            throw Abort(.unauthorized)
        }
    }

    func authorizeOptional(_: GeneratedSecurityRequest) async throws {}
}
