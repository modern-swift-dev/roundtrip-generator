// Generated code. Do not edit.
import Foundation
import Vapor

public enum ShowcaseWebSocketsChatOperationServerMessage: Sendable {
    case accepted(ShowcaseWebSocketsChatReceipt)
    case rejected(ShowcaseWebSocketsChatRejection)
    case message(ShowcaseWebSocketsChatMessage)
    case memberTyping(ShowcaseWebSocketsChatMember)
    case roomClosing
}

extension ShowcaseWebSocketsChatOperationServerMessage: GeneratedServerChannelMessage {
    public func generatedChannelFrame() throws -> String {
        switch self {
            case let .accepted(data):
                try GeneratedChannelFrame.encode(type: "accepted", data: data)
            case let .rejected(data):
                try GeneratedChannelFrame.encode(type: "rejected", data: data)
            case let .message(data):
                try GeneratedChannelFrame.encode(type: "message", data: data)
            case let .memberTyping(data):
                try GeneratedChannelFrame.encode(type: "member_typing", data: data)
            case .roomClosing:
                try GeneratedChannelFrame.encode(type: "room_closing")
        }
    }
}
