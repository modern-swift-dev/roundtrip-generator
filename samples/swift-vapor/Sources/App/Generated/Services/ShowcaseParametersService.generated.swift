// Generated code. Do not edit.
import Foundation
import Vapor

public protocol ShowcaseParametersService: Sendable {
    func echoDates(_ request: ShowcaseParametersEchoDatesOperationRequest) async throws -> GeneratedResponse<ShowcaseParametersDateEcho>
}

public struct NotImplementedShowcaseParametersService: ShowcaseParametersService {
    public init() {
    }
    public func echoDates(_: ShowcaseParametersEchoDatesOperationRequest) async throws -> GeneratedResponse<ShowcaseParametersDateEcho> {
        throw Abort(.notImplemented)
    }
}
