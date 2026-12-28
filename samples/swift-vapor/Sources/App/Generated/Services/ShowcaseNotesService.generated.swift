// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public protocol ShowcaseNotesService: Sendable {
    func echoNotes(_ request: ShowcaseNotesEchoNotesOperationRequest) async throws -> GeneratedResponse<ShowcaseNotesNotePair>
}

public struct NotImplementedShowcaseNotesService: ShowcaseNotesService {
    public init() {
    }
    public func echoNotes(_: ShowcaseNotesEchoNotesOperationRequest) async throws -> GeneratedResponse<ShowcaseNotesNotePair> {
        throw Abort(.notImplemented)
    }
}
