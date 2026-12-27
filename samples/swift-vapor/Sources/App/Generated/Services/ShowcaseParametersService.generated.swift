// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public protocol ShowcaseParametersService: Sendable {
    func echoDates(_ request: ShowcaseParametersEchoDatesOperationRequest) async throws -> GeneratedResponse<ShowcaseParametersDateEcho>
    func echoValues(_ request: ShowcaseParametersEchoValuesOperationRequest) async throws -> GeneratedResponse<ShowcaseParametersValueEcho>
    func echoTimes(_ request: ShowcaseParametersEchoTimesOperationRequest) async throws -> GeneratedResponse<ShowcaseParametersTimeEcho>
}

public struct NotImplementedShowcaseParametersService: ShowcaseParametersService {
    public init() {
    }
    public func echoDates(_: ShowcaseParametersEchoDatesOperationRequest) async throws -> GeneratedResponse<ShowcaseParametersDateEcho> {
        throw Abort(.notImplemented)
    }
    public func echoValues(_: ShowcaseParametersEchoValuesOperationRequest) async throws -> GeneratedResponse<ShowcaseParametersValueEcho> {
        throw Abort(.notImplemented)
    }
    public func echoTimes(_: ShowcaseParametersEchoTimesOperationRequest) async throws -> GeneratedResponse<ShowcaseParametersTimeEcho> {
        throw Abort(.notImplemented)
    }
}
