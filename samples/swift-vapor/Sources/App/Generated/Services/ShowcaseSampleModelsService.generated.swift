// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public protocol ShowcaseSampleModelsService: Sendable {
    func getMatrix(_ request: ShowcaseSampleModelsGetMatrixOperationRequest) async throws -> GeneratedResponse<ShowcaseSampleModelsPrimitiveMatrix>
    func createNotification(_ request: ShowcaseSampleModelsCreateNotificationOperationRequest) async throws -> GeneratedResponse<ShowcaseNotificationEnvelope>
}

public struct NotImplementedShowcaseSampleModelsService: ShowcaseSampleModelsService {
    public init() {
    }
    public func getMatrix(_: ShowcaseSampleModelsGetMatrixOperationRequest) async throws -> GeneratedResponse<ShowcaseSampleModelsPrimitiveMatrix> {
        throw Abort(.notImplemented)
    }
    public func createNotification(_: ShowcaseSampleModelsCreateNotificationOperationRequest) async throws -> GeneratedResponse<ShowcaseNotificationEnvelope> {
        throw Abort(.notImplemented)
    }
}
