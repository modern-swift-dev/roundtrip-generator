import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
// ☠️☠️☠️ This is generated code, modify at your own risk
/// An event of a resumable event stream, with the last event ID the stream set before it.
public struct StreamMessage<Event: Sendable>: Sendable {
    /// The event.
    public let event: Event

    /// The last event ID the stream set before this event, or `nil` when none is set.
    ///
    /// Pass it as `lastEventId` when reopening the stream to resume it.
    public let id: String?

    public init(event: Event, id: String?) {
        self.event = event
        self.id = id
    }
}
// ☠️☠️☠️ This is generated code, modify at your own risk
extension AsyncThrowingStream where Failure == any Error {
    /// Maps server-sent events to elements, skipping the events `transform` returns `nil` for.
    ///
    /// The stream ends when the server closes the connection, and ends with the error
    /// `transform` or the transfer throws. Cancelling the iteration closes the connection.
    static func decoding(
        _ events: sending ServerSentEvents,
        transform: @escaping @Sendable (ServerSentEvent) throws -> Element?
    ) -> AsyncThrowingStream<Element, any Error> {
        let (stream, continuation) = AsyncThrowingStream.makeStream()
        let task = Task {
            do {
                for try await event in events {
                    if let element = try transform(event) {
                        continuation.yield(element)
                    }
                }
                continuation.finish()
            } catch {
                continuation.finish(throwing: error)
            }
        }
        continuation.onTermination = { _ in
            task.cancel()
        }
        return stream
    }
}
// ☠️☠️☠️ This is generated code, modify at your own risk
extension ServerSentEvent {
    /// Decodes the JSON event data.
    ///
    /// - throws: `ApiError.responseDecodingFailed` when the data does not decode.
    func decodedData<T: Decodable>(decoder: JSONDecoder) throws -> T {
        let data = Data(data.utf8)
        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw ApiError.responseDecodingFailed(data, error)
        }
    }
}