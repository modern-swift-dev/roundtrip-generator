import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST

// ☠️☠️☠️ This is generated code, modify at your own risk
// sourcery: AutoMockable
public protocol ShowcaseParametersApiAsyncAwaitProtocol: Sendable {
    func echoDates(
        request: ShowcaseParametersApi.EchoDatesOperation.Request
    ) async throws -> ApiOperationResult<ShowcaseParametersApi.EchoDatesOperation.Response>
}

// ☠️☠️☠️ This is generated code, modify at your own risk
public final class ShowcaseParametersApi: ShowcaseParametersApiAsyncAwaitProtocol, Sendable {
    private let client: any RestClientProtocol
    public init(client: any RestClientProtocol) {
        self.client = client
    }
    public func echoDates(request: EchoDatesOperation.Request) async throws -> ApiOperationResult<EchoDatesOperation.Response> {
        return try await client.execute(
            request: request,
            validStatusCode: [200]
        )
    }
}