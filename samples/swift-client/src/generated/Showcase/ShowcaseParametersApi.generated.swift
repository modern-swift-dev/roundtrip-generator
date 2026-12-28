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
    func echoNames(
        request: ShowcaseParametersApi.EchoNamesOperation.Request
    ) async throws -> AsyncThrowingStream<ShowcaseParametersApi.EchoNamesOperation.Event, any Error>
    func echoParts(
        request: ShowcaseParametersApi.EchoPartsOperation.Request, progress: Progress?
    ) async throws -> ApiOperationResult<ShowcaseParametersApi.EchoPartsOperation.Response>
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
    public func echoNames(request: EchoNamesOperation.Request) async throws -> AsyncThrowingStream<EchoNamesOperation.Event, any Error> {
        var adaptedRequest = request
        if adaptedRequest.apiKey.isEmpty {
            adaptedRequest.apiKey = try await client.requireApiKey()
        }
        let events = try await client.serverSentEvents(
            request: adaptedRequest,
            validStatusCode: [200]
        )
        // Capturing the client keeps its network session open while the stream is iterated.
        let client = self.client
        return .decoding(events) { serverSentEvent in
            try EchoNamesOperation.Event(serverSentEvent: serverSentEvent, decoder: client.decoder)
        }
    }
    public func echoParts(request: EchoPartsOperation.Request, progress: Progress?) async throws -> ApiOperationResult<EchoPartsOperation.Response> {
        var adaptedRequest = request
        if adaptedRequest.apiKey.isEmpty {
            adaptedRequest.apiKey = try await client.requireApiKey()
        }
        return try await client.postMultipart(
            request: adaptedRequest,
            progress: progress,
            validStatusCode: [200]
        )
    }
}