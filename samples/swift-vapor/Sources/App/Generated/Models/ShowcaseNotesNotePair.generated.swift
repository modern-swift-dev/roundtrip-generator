// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public struct ShowcaseNotesNotePair: Codable, Sendable {
    public var extra: ShowcaseNotesExtraNote
    public var same: ShowcaseNotesSameNote
    public init(extra: ShowcaseNotesExtraNote, same: ShowcaseNotesSameNote) {
        self.extra = extra
        self.same = same
    }
}
