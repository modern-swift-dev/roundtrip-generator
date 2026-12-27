// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public protocol MetaInfoService: Sendable {
    func get(_ request: MetaInfoGetOperationRequest) async throws -> GeneratedResponse<MetaApiMeta>
}

public struct NotImplementedMetaInfoService: MetaInfoService {
    public init() {
    }
    public func get(_: MetaInfoGetOperationRequest) async throws -> GeneratedResponse<MetaApiMeta> {
        throw Abort(.notImplemented)
    }
}
