// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public protocol ShowcaseAgreementsService: Sendable {
    func createAgreement(_ request: ShowcaseAgreementsCreateAgreementOperationRequest) async throws -> GeneratedResponse<ShowcaseAgreementsAgreement>
    func replaceAgreements(_ request: ShowcaseAgreementsReplaceAgreementsOperationRequest) async throws -> GeneratedResponse<[ShowcaseAgreementsAgreement]>
}

public struct NotImplementedShowcaseAgreementsService: ShowcaseAgreementsService {
    public init() {
    }
    public func createAgreement(_: ShowcaseAgreementsCreateAgreementOperationRequest) async throws -> GeneratedResponse<ShowcaseAgreementsAgreement> {
        throw Abort(.notImplemented)
    }
    public func replaceAgreements(_: ShowcaseAgreementsReplaceAgreementsOperationRequest) async throws -> GeneratedResponse<[ShowcaseAgreementsAgreement]> {
        throw Abort(.notImplemented)
    }
}
