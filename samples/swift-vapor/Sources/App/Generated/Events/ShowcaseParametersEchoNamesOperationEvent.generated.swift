// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public enum ShowcaseParametersEchoNamesOperationEvent: Sendable {
    case names([String])
}

extension ShowcaseParametersEchoNamesOperationEvent: GeneratedServerSentEventConvertible {
    public func generatedServerSentEvent() throws -> GeneratedServerSentEvent {
        switch self {
        case let .names(data):
            try GeneratedServerSentEvent(name: "names", data: data)
        }
    }
}
