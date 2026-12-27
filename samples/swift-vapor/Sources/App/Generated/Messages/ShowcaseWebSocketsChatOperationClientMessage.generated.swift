// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public enum ShowcaseWebSocketsChatOperationClientMessage: Sendable {
    case say(ShowcaseWebSocketsChatDraft)
    case typing
}

extension ShowcaseWebSocketsChatOperationClientMessage: GeneratedClientChannelMessage {
    public init?(generatedChannelFrame frame: String) throws {
        switch try GeneratedChannelFrame.type(of: frame) {
        case "say":
            self = try .say(GeneratedChannelFrame.data(of: frame, as: ShowcaseWebSocketsChatDraft.self))
        case "typing":
            self = .typing
            default:
                return nil
        }
    }
}
