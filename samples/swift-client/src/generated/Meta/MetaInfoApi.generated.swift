import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST

// ☠️☠️☠️ This is generated code, modify at your own risk
// sourcery: AutoMockable
public protocol MetaInfoApiAsyncAwaitProtocol: Sendable {
    func get(
        request: MetaInfoApi.GetOperation.Request
    ) async throws -> ApiOperationResult<MetaInfoApi.GetOperation.Response>
}

// ☠️☠️☠️ This is generated code, modify at your own risk
public final class MetaInfoApi: MetaInfoApiAsyncAwaitProtocol, Sendable {
    private let client: any RestClientProtocol
    public init(client: any RestClientProtocol) {
        self.client = client
    }
    public func get(request: GetOperation.Request) async throws -> ApiOperationResult<GetOperation.Response> {
        return try await client.execute(
            request: request,
            validStatusCode: [200]
        )
    }
}