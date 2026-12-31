// ☠️☠️☠️ This is generated code, modify at your own risk
import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST

// sourcery: AutoMockable
public protocol ShowcaseAgreementsApiAsyncAwaitProtocol: Sendable {
    func createAgreement(
        request: ShowcaseAgreementsApi.CreateAgreementOperation.Request
    ) async throws -> ApiOperationResult<ShowcaseAgreementsApi.CreateAgreementOperation.Response>
    func replaceAgreements(
        request: ShowcaseAgreementsApi.ReplaceAgreementsOperation.Request
    ) async throws -> ApiOperationResult<ShowcaseAgreementsApi.ReplaceAgreementsOperation.Response>
}

public final class ShowcaseAgreementsApi: ShowcaseAgreementsApiAsyncAwaitProtocol, Sendable {
    private let client: any RestClientProtocol
    public init(client: any RestClientProtocol) {
        self.client = client
    }
    public func createAgreement(request: CreateAgreementOperation.Request) async throws -> ApiOperationResult<CreateAgreementOperation.Response> {
        return try await client.execute(
            request: request,
            validStatusCode: [200]
        )
    }
    public func replaceAgreements(request: ReplaceAgreementsOperation.Request) async throws -> ApiOperationResult<ReplaceAgreementsOperation.Response> {
        return try await client.execute(
            request: request,
            validStatusCode: [200]
        )
    }
}