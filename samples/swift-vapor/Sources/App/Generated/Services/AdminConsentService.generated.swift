// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public protocol AdminConsentService: Sendable {
    func create(_ request: AdminConsentCreateOperationRequest) async throws -> GeneratedResponse<AdminConsentIdConsent>
    func patch(_ request: AdminConsentPatchOperationRequest) async throws -> GeneratedResponse<AdminConsentIdConsent>
    func get(_ request: AdminConsentGetOperationRequest) async throws -> GeneratedResponse<AdminConsentIdentifiedConsent>
}

public struct NotImplementedAdminConsentService: AdminConsentService {
    public init() {
    }
    public func create(_: AdminConsentCreateOperationRequest) async throws -> GeneratedResponse<AdminConsentIdConsent> {
        throw Abort(.notImplemented)
    }
    public func patch(_: AdminConsentPatchOperationRequest) async throws -> GeneratedResponse<AdminConsentIdConsent> {
        throw Abort(.notImplemented)
    }
    public func get(_: AdminConsentGetOperationRequest) async throws -> GeneratedResponse<AdminConsentIdentifiedConsent> {
        throw Abort(.notImplemented)
    }
}
