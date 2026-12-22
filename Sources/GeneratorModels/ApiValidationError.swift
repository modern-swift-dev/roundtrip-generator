import Foundation

/// An error for an API description that generators cannot accept.
public enum ApiValidationError: LocalizedError, Equatable, Sendable {
    /// The description is invalid; the string says why.
    case failed(String)

    var localizedDescription: String {
        switch self {
            case let .failed(msg):
                msg
        }
    }

    /// The failure message.
    public var errorDescription: String? {
        switch self {
            case let .failed(msg):
                msg
        }
    }

    /// The failure message, the same as ``errorDescription``.
    public var failureReason: String? {
        switch self {
            case let .failed(msg):
                msg
        }
    }
}
