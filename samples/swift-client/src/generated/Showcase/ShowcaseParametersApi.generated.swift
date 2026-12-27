// ☠️☠️☠️ This is generated code, modify at your own risk
import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST

// sourcery: AutoMockable
public protocol ShowcaseParametersApiAsyncAwaitProtocol: Sendable {
    func echoDates(
        request: ShowcaseParametersApi.EchoDatesOperation.Request
    ) async throws -> ApiOperationResult<ShowcaseParametersApi.EchoDatesOperation.Response>
    func echoValues(
        request: ShowcaseParametersApi.EchoValuesOperation.Request
    ) async throws -> ApiOperationResult<ShowcaseParametersApi.EchoValuesOperation.Response>
    func echoTimes(
        request: ShowcaseParametersApi.EchoTimesOperation.Request
    ) async throws -> ApiOperationResult<ShowcaseParametersApi.EchoTimesOperation.Response>
}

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
    public func echoValues(request: EchoValuesOperation.Request) async throws -> ApiOperationResult<EchoValuesOperation.Response> {
        return try await client.execute(
            request: request,
            validStatusCode: [200]
        )
    }
    public func echoTimes(request: EchoTimesOperation.Request) async throws -> ApiOperationResult<EchoTimesOperation.Response> {
        return try await client.execute(
            request: request,
            validStatusCode: [200]
        )
    }
}