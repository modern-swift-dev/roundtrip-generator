// Generated code. Do not edit.
import Foundation
import Vapor

public enum ShowcaseEventStreamsGenerateReportOperationEvent: Sendable {
    case progress(ShowcaseEventStreamsReportProgress)
    case rowReady(ShowcaseEventStreamsReportRow)
    case completed(ShowcaseEventStreamsReportSummary)
    case failed(ShowcaseEventStreamsReportFailure)
}

extension ShowcaseEventStreamsGenerateReportOperationEvent: GeneratedServerSentEventConvertible {
    public func generatedServerSentEvent() throws -> GeneratedServerSentEvent {
        switch self {
            case let .progress(data):
                try GeneratedServerSentEvent(name: "progress", data: data)
            case let .rowReady(data):
                try GeneratedServerSentEvent(name: "row_ready", data: data)
            case let .completed(data):
                try GeneratedServerSentEvent(name: "completed", data: data)
            case let .failed(data):
                try GeneratedServerSentEvent(name: "failed", data: data)
        }
    }
}
