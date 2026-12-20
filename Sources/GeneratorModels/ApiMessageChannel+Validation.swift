import Foundation

/// The side of a message channel that sends a message.
public enum ApiChannelDirection: String, Sendable, Equatable {
    /// Messages the client sends to the server.
    case client

    /// Messages the server sends to the client.
    case server
}

/// A rule broken by a message-channel declaration.
public enum ApiMessageChannelViolation: Sendable, Equatable {
    /// A direction declares no messages.
    case noMessages(ApiChannelDirection)

    /// A message in the direction has an empty wire name.
    case emptyRawName(ApiChannelDirection)

    /// Two messages of one direction share a wire name.
    case duplicateRawName(ApiChannelDirection, String)

    /// Two messages of one direction have mapped names that collide in generated code. Names collide
    /// when they differ only by case or punctuation, because targets apply their own naming. Ex: `member_typing` and `memberTyping`
    case duplicatePropertyName(ApiChannelDirection, String)

    /// The operation's method is not `GET`, the only method a WebSocket handshake uses.
    case notGetMethod(HttpMethod)

    /// The operation declares a request body, which a WebSocket handshake cannot carry.
    case requestBody

    /// The acceptable statuses are not exactly `101 Switching Protocols`.
    case notSwitchingProtocols([Int])

    /// A cookie parameter, which a browser client cannot set on a WebSocket handshake.
    case cookieParameter(String)

    /// An `Idempotency-Key` header, whose stored-response replay has no meaning for a long-lived channel.
    case idempotencyKey

    /// A public error or success response override, whose body a client cannot read from a refused handshake.
    case handshakeResponse(status: Int)

    /// A public error or success response override declares a message channel.
    /// Only an operation's main response can be one.
    case notMainResponse(status: Int)
}

/// A generation target, named in errors about definitions it cannot generate yet.
public enum ApiGenerationTarget: String, Sendable, Equatable {
    case swiftClient = "Swift client"
    case vapor = "Vapor"
    case kotlinMultiplatformClient = "Kotlin Multiplatform client"
    case androidClient = "Android client"
    case springBoot = "Spring Boot"
    case typeScriptClient = "TypeScript client"
    case expressBackend = "Express backend"
    case openApi = "OpenAPI"
}

/// An error raised by an operation's message-channel declaration.
public enum ApiMessageChannelError: Error, LocalizedError, Sendable, Equatable {
    /// The declaration breaks a model rule, whatever the generation target.
    case invalid(operationName: String, violation: ApiMessageChannelViolation)

    /// The generation target does not support message channels yet.
    case unsupported(operationName: String, target: ApiGenerationTarget)

    public var errorDescription: String? {
        switch self {
            case let .invalid(operationName, violation):
                "Operation \(operationName) has an invalid message channel: \(violation.reason)"
            case let .unsupported(operationName, target):
                "Operation \(operationName) declares a message channel, which the \(target.rawValue) target does not support yet"
        }
    }
}

private extension ApiMessageChannelViolation {
    var reason: String {
        switch self {
            case let .noMessages(direction):
                "it must declare at least one \(direction.rawValue) message"
            case let .emptyRawName(direction):
                "a \(direction.rawValue) message has an empty wire name"
            case let .duplicateRawName(direction, name):
                "more than one \(direction.rawValue) message has the wire name \"\(name)\""
            case let .duplicatePropertyName(direction, name):
                "more than one \(direction.rawValue) message has the mapped name \"\(name)\""
            case let .notGetMethod(method):
                "its method is \(method.httpMethod), but a WebSocket handshake is a GET"
            case .requestBody:
                "it declares a request body, which a WebSocket handshake cannot carry"
            case let .notSwitchingProtocols(statuses):
                "its acceptable statuses are \(statuses), but a WebSocket handshake accepts only 101"
            case let .cookieParameter(name):
                "parameter \(name) is a cookie, which a browser cannot set on a WebSocket"
            case .idempotencyKey:
                "it takes an Idempotency-Key, but a message channel has no response to replay"
            case let .handshakeResponse(status):
                "it declares a response for status \(status), but clients cannot read the body of a refused handshake"
            case let .notMainResponse(status):
                "the response for status \(status) declares a message channel, but only the main response can"
        }
    }
}

public extension ApiPackage {
    /// Validates every message-channel declaration in the package and its referenced modules.
    func validateMessageChannels() throws {
        for operation in operationsIncludingReferencedModules {
            if let violation = operation.messageChannelViolation {
                throw ApiMessageChannelError.invalid(operationName: operation.name, violation: violation)
            }
        }
    }

    /// Fails generation for a target that cannot generate message channels yet.
    func rejectMessageChannels(target: ApiGenerationTarget) throws {
        if let operation = operationsIncludingReferencedModules.first(where: { $0.response.messageChannel != nil }) {
            throw ApiMessageChannelError.unsupported(operationName: operation.name, target: target)
        }
    }
}

private extension ApiPackage {
    var operationsIncludingReferencedModules: [ApiOperation] {
        (referencedModules + modules).flatMap(\.definitions).flatMap(\.operations)
    }
}

private extension ApiOperation {
    var messageChannelViolation: ApiMessageChannelViolation? {
        let overrides = successResponses.map { ($0.status, $0.response) } + publicErrors.map { ($0.status, $0.response) }
        if let (status, _) = overrides.first(where: { $0.1.messageChannel != nil }) {
            return .notMainResponse(status: status)
        }
        guard let channel = response.messageChannel else {
            return nil
        }
        for (direction, messages) in [(ApiChannelDirection.client, channel.clientMessages), (.server, channel.serverMessages)] {
            if let violation = messages.violation(direction: direction) {
                return violation
            }
        }
        if method != .get {
            return .notGetMethod(method)
        }
        if case .none = request {} else {
            return .requestBody
        }
        if clientAcceptableStatuses != [101] {
            return .notSwitchingProtocols(clientAcceptableStatuses)
        }
        let idempotencyKey = ApiParameter.predefined.idempotencyKey.rawName
        if parameters.contains(where: { $0.location == .header && $0.rawName.caseInsensitiveCompare(idempotencyKey) == .orderedSame }) {
            return .idempotencyKey
        }
        if let parameter = parameters.first(where: { $0.location == .cookie }) {
            return .cookieParameter(parameter.rawName)
        }
        if let (status, _) = overrides.first {
            return .handshakeResponse(status: status)
        }
        return nil
    }
}

private extension [ApiChannelMessage] {
    func violation(direction: ApiChannelDirection) -> ApiMessageChannelViolation? {
        if isEmpty {
            return .noMessages(direction)
        }
        if map(\.rawName).contains(where: \.isEmpty) {
            return .emptyRawName(direction)
        }
        if let name = map(\.rawName).firstDuplicate(by: \.self) {
            return .duplicateRawName(direction, name)
        }
        if let name = map(\.propertyName).firstDuplicate(by: \.namingKey) {
            return .duplicatePropertyName(direction, name)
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
