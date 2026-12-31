// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public struct ShowcaseRoutesGetTeamEntryOperationRequest: Sendable {
    public var team: String
    public var kind: String
    public var entry: String
    public init(team: String, kind: String, entry: String) {
        self.team = team
        self.kind = kind
        self.entry = entry
    }
}
