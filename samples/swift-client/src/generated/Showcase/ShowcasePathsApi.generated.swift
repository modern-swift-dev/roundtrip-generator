// ☠️☠️☠️ This is generated code, modify at your own risk
import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST

// sourcery: AutoMockable
public protocol ShowcasePathsApiAsyncAwaitProtocol: Sendable {
    func plain(
        request: ShowcasePathsApi.PlainOperation.Request
    ) async throws -> ApiOperationResult<ShowcasePathsApi.PlainOperation.Response>
    func encoded(
        request: ShowcasePathsApi.EncodedOperation.Request
    ) async throws -> ApiOperationResult<ShowcasePathsApi.EncodedOperation.Response>
    func punctuation(
        request: ShowcasePathsApi.PunctuationOperation.Request
    ) async throws -> ApiOperationResult<ShowcasePathsApi.PunctuationOperation.Response>
    func punctuationEncoded(
        request: ShowcasePathsApi.PunctuationEncodedOperation.Request
    ) async throws -> ApiOperationResult<ShowcasePathsApi.PunctuationEncodedOperation.Response>
    func reserved(
        request: ShowcasePathsApi.ReservedOperation.Request
    ) async throws -> ApiOperationResult<ShowcasePathsApi.ReservedOperation.Response>
    func quoted(
        request: ShowcasePathsApi.QuotedOperation.Request
    ) async throws -> ApiOperationResult<ShowcasePathsApi.QuotedOperation.Response>
    func percent(
        request: ShowcasePathsApi.PercentOperation.Request
    ) async throws -> ApiOperationResult<ShowcasePathsApi.PercentOperation.Response>
    func wildcards(
        request: ShowcasePathsApi.WildcardsOperation.Request
    ) async throws -> ApiOperationResult<ShowcasePathsApi.WildcardsOperation.Response>
    func batch(
        request: ShowcasePathsApi.BatchOperation.Request
    ) async throws -> ApiOperationResult<ShowcasePathsApi.BatchOperation.Response>
    func upper(
        request: ShowcasePathsApi.UpperOperation.Request
    ) async throws -> ApiOperationResult<ShowcasePathsApi.UpperOperation.Response>
    func lower(
        request: ShowcasePathsApi.LowerOperation.Request
    ) async throws -> ApiOperationResult<ShowcasePathsApi.LowerOperation.Response>
    func hyphen(
        request: ShowcasePathsApi.HyphenOperation.Request
    ) async throws -> ApiOperationResult<ShowcasePathsApi.HyphenOperation.Response>
    func symbols(
        request: ShowcasePathsApi.SymbolsOperation.Request
    ) async throws -> ApiOperationResult<ShowcasePathsApi.SymbolsOperation.Response>
}

public final class ShowcasePathsApi: ShowcasePathsApiAsyncAwaitProtocol, Sendable {
    private let client: any RestClientProtocol
    public init(client: any RestClientProtocol) {
        self.client = client
    }
    public func plain(request: PlainOperation.Request) async throws -> ApiOperationResult<PlainOperation.Response> {
        return try await client.execute(
            request: request,
            validStatusCode: [200]
        )
    }
    public func encoded(request: EncodedOperation.Request) async throws -> ApiOperationResult<EncodedOperation.Response> {
        return try await client.execute(
            request: request,
            validStatusCode: [200]
        )
    }
    public func punctuation(request: PunctuationOperation.Request) async throws -> ApiOperationResult<PunctuationOperation.Response> {
        return try await client.execute(
            request: request,
            validStatusCode: [200]
        )
    }
    public func punctuationEncoded(request: PunctuationEncodedOperation.Request) async throws -> ApiOperationResult<PunctuationEncodedOperation.Response> {
        return try await client.execute(
            request: request,
            validStatusCode: [200]
        )
    }
    public func reserved(request: ReservedOperation.Request) async throws -> ApiOperationResult<ReservedOperation.Response> {
        return try await client.execute(
            request: request,
            validStatusCode: [200]
        )
    }
    public func quoted(request: QuotedOperation.Request) async throws -> ApiOperationResult<QuotedOperation.Response> {
        return try await client.execute(
            request: request,
            validStatusCode: [200]
        )
    }
    public func percent(request: PercentOperation.Request) async throws -> ApiOperationResult<PercentOperation.Response> {
        return try await client.execute(
            request: request,
            validStatusCode: [200]
        )
    }
    public func wildcards(request: WildcardsOperation.Request) async throws -> ApiOperationResult<WildcardsOperation.Response> {
        return try await client.execute(
            request: request,
            validStatusCode: [200]
        )
    }
    public func batch(request: BatchOperation.Request) async throws -> ApiOperationResult<BatchOperation.Response> {
        return try await client.execute(
            request: request,
            validStatusCode: [200]
        )
    }
    public func upper(request: UpperOperation.Request) async throws -> ApiOperationResult<UpperOperation.Response> {
        return try await client.execute(
            request: request,
            validStatusCode: [200]
        )
    }
    public func lower(request: LowerOperation.Request) async throws -> ApiOperationResult<LowerOperation.Response> {
        return try await client.execute(
            request: request,
            validStatusCode: [200]
        )
    }
    public func hyphen(request: HyphenOperation.Request) async throws -> ApiOperationResult<HyphenOperation.Response> {
        return try await client.execute(
            request: request,
            validStatusCode: [200]
        )
    }
    public func symbols(request: SymbolsOperation.Request) async throws -> ApiOperationResult<SymbolsOperation.Response> {
        return try await client.execute(
            request: request,
            validStatusCode: [200]
        )
    }
}