// ☠️☠️☠️ This is generated code, modify at your own risk
import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST

// sourcery: AutoMockable
public protocol ShowcaseNotesApiAsyncAwaitProtocol: Sendable {
    func echoNotes(
        request: ShowcaseNotesApi.EchoNotesOperation.Request
    ) async throws -> ApiOperationResult<ShowcaseNotesApi.EchoNotesOperation.Response>
}

public final class ShowcaseNotesApi: ShowcaseNotesApiAsyncAwaitProtocol, Sendable {
    private let client: any RestClientProtocol
    public init(client: any RestClientProtocol) {
        self.client = client
    }
    public func echoNotes(request: EchoNotesOperation.Request) async throws -> ApiOperationResult<EchoNotesOperation.Response> {
        return try await client.execute(
            request: request,
            validStatusCode: [200]
        )
    }
}