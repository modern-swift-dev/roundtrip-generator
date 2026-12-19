import Foundation

/// A rule broken by an event-stream declaration.
public enum ApiEventStreamViolation: Sendable, Equatable {
    /// The event stream declares no events.
    case noEvents

    /// An event's wire name cannot be written on one SSE `event:` line: it is empty or contains a line break.
    case unframableRawName(String)

    /// Two events share a wire name.
    case duplicateRawName(String)

    /// Two events' mapped names collide in generated code. Names collide when they differ only
    /// by case or punctuation, because targets apply their own naming. Ex: `tool_call` and `toolCall`
    case duplicatePropertyName(String)

    /// A public error or success response override declares an event stream.
    /// Only an operation's main response can be one.
    case notMainResponse(status: Int)

    /// An acceptable status cannot carry a stream: it is not 2xx, or it is a bodyless 2xx (204, 205).
    case unstreamableStatus(Int)
}

/// An error raised by an operation's event-stream declaration.
public enum ApiEventStreamError: Error, LocalizedError, Sendable, Equatable {
    /// The declaration breaks a model rule, whatever the generation target.
    case invalid(operationName: String, violation: ApiEventStreamViolation)

    public var errorDescription: String? {
        switch self {
            case let .invalid(operationName, violation):
                "Operation \(operationName) has an invalid event stream: \(violation.reason)"
        }
    }
}

private extension ApiEventStreamViolation {
    var reason: String {
        switch self {
            case .noEvents:
                "it must declare at least one event"
            case let .unframableRawName(name):
                "the wire name \(name.debugDescription) cannot be written on one event line"
            case let .duplicateRawName(name):
                "more than one event has the wire name \"\(name)\""
            case let .duplicatePropertyName(name):
                "more than one event has the mapped name \"\(name)\""
            case let .notMainResponse(status):
                "the response for status \(status) declares an event stream, but only the main response can"
            case let .unstreamableStatus(status):
                "acceptable status \(status) cannot carry a stream"
        }
    }
}

public extension ApiPackage {
    /// Validates every event-stream declaration in the package and its referenced modules.
    func validateEventStreams() throws {
        for operation in operationsIncludingReferencedModules {
            if let violation = operation.eventStreamViolation {
                throw ApiEventStreamError.invalid(operationName: operation.name, violation: violation)
            }
        }
    }
}

private extension ApiPackage {
    var operationsIncludingReferencedModules: [ApiOperation] {
        (referencedModules + modules).flatMap(\.definitions).flatMap(\.operations)
    }
}

private extension ApiOperation {
    var eventStreamViolation: ApiEventStreamViolation? {
        let overrides = successResponses.map { ($0.status, $0.response) } + publicErrors.map { ($0.status, $0.response) }
        if let (status, _) = overrides.first(where: { $0.1.eventStream != nil }) {
            return .notMainResponse(status: status)
        }
        guard let stream = response.eventStream else {
            return nil
        }
        if stream.events.isEmpty {
            return .noEvents
        }
        if let name = stream.events.map(\.rawName).first(where: { $0.isEmpty || $0.unicodeScalars.contains { $0 == "\n" || $0 == "\r" } }) {
            return .unframableRawName(name)
        }
        if let name = stream.events.map(\.rawName).firstDuplicate(by: \.self) {
            return .duplicateRawName(name)
        }
        if let name = stream.events.map(\.propertyName).firstDuplicate(by: \.namingKey) {
            return .duplicatePropertyName(name)
        }
        if let status = clientAcceptableStatuses.first(where: { !(200 ... 299).contains($0) || $0 == 204 || $0 == 205 }) {
            return .unstreamableStatus(status)
        }
        return nil
    }
}

private extension [String] {
    func firstDuplicate(by key: (String) -> String) -> String? {
        var seen: Set<String> = []
        return first { !seen.insert(key($0)).inserted }
    }
}

private extension String {
    /// The name with case and punctuation removed, so names that targets would generate identically compare equal.
    var namingKey: String {
        String(lowercased().filter { $0.isLetter || $0.isNumber })
    }
}
