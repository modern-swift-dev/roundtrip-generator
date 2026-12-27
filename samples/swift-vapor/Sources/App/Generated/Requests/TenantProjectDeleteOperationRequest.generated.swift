// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public struct TenantProjectDeleteOperationRequest: Sendable {
    public var tenantId: String
    public var projectId: String
    public init(tenantId: String, projectId: String) {
        self.tenantId = tenantId
        self.projectId = projectId
    }
}
