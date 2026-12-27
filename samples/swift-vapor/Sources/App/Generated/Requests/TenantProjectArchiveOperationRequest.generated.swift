// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public struct TenantProjectArchiveOperationRequest: Sendable {
    public var tenantId: String
    public var projectId: String
    public var cascade: Bool
    public var idempotencyKey: String
    public var apiKey: String
    public init(tenantId: String, projectId: String, cascade: Bool, idempotencyKey: String, apiKey: String) {
        self.tenantId = tenantId
        self.projectId = projectId
        self.cascade = cascade
        self.idempotencyKey = idempotencyKey
        self.apiKey = apiKey
    }
}
