import Foundation
import GeneratorBuilder
import GeneratorModels
import SwiftApiGenerator
import SwiftSyntax
import SwiftSyntaxBuilder

struct SwiftVaporOperationEmitter {
    let module: ApiModule
    let definition: ApiService
    let registry: SwiftVaporTypeRegistry
    let sourceRoot: String
    let packageImports: [ApiImport]
    let routes: SwiftVaporRoutes

    private var serviceName: String {
        definition.swiftVaporServiceTypeName(moduleName: module.name)
    }

    private var controllerName: String {
        definition.swiftVaporControllerTypeName(moduleName: module.name)
    }

    func requestFiles() -> [SwiftVaporGeneratedTextFile] {
        routableOperations.map { operation in
            SwiftVaporGeneratedTextFile(
                relativePath: "\(sourceRoot)/Generated/Requests/\(operation.swiftVaporRequestTypeName(moduleName: module.name, definitionName: definition.name)).generated.swift",
                syntax: requestFileSyntax(operation),
            )
        }
    }

    func eventFiles() -> [SwiftVaporGeneratedTextFile] {
        routableOperations.compactMap { operation in
            operation.response.eventStream.map { stream in
                SwiftVaporGeneratedTextFile(
                    relativePath: "\(sourceRoot)/Generated/Events/\(eventTypeName(operation)).generated.swift",
                    syntax: eventFileSyntax(operation, stream: stream),
                )
            }
        }
    }

    func messageFiles() -> [SwiftVaporGeneratedTextFile] {
        routableOperations.flatMap { operation -> [SwiftVaporGeneratedTextFile] in
            guard let channel = operation.response.messageChannel else {
                return []
            }
            return [
                SwiftVaporGeneratedTextFile(
                    relativePath: "\(sourceRoot)/Generated/Messages/\(clientMessageTypeName(operation)).generated.swift",
                    syntax: clientMessageFileSyntax(operation, messages: channel.clientMessages),
                ),
                SwiftVaporGeneratedTextFile(
                    relativePath: "\(sourceRoot)/Generated/Messages/\(serverMessageTypeName(operation)).generated.swift",
                    syntax: serverMessageFileSyntax(operation, messages: channel.serverMessages),
                )
            ]
        }
    }

    func serviceFile() -> SwiftVaporGeneratedTextFile {
        SwiftVaporGeneratedTextFile(
            relativePath: "\(sourceRoot)/Generated/Services/\(serviceName).generated.swift",
            syntax: serviceFileSyntax(),
        )
    }

    func controllerFile() -> SwiftVaporGeneratedTextFile {
        SwiftVaporGeneratedTextFile(
            relativePath: "\(sourceRoot)/Generated/Controllers/\(controllerName).generated.swift",
            syntax: controllerFileSyntax(),
        )
    }

    private func requestFileSyntax(_ operation: ApiOperation) -> SourceFileSyntax {
        let requestName = operation.swiftVaporRequestTypeName(moduleName: module.name, definitionName: definition.name)
        let properties = requestProperties(operation)
        let request = SwiftGeneratedSyntax.parse("request \(requestName)") {
            try StructDeclSyntax("public struct \(raw: requestName)\(raw: requestConformanceClause(operation))") {
                for property in properties {
                    try VariableDeclSyntax("public var \(raw: property.name): \(raw: property.type)")
                }
                initializer(properties: properties)
            }
        }
        return SwiftVaporSyntax.sourceFile(
            imports: importLines(for: [operation]),
            declarations: multipartBodyDeclarations(operation) + [DeclSyntax(request)],
        )
    }

    private func eventTypeName(_ operation: ApiOperation) -> String {
        operation.swiftVaporEventTypeName(moduleName: module.name, definitionName: definition.name)
    }

    private func eventFileSyntax(_ operation: ApiOperation, stream: ApiEventStream) -> SourceFileSyntax {
        let eventName = eventTypeName(operation)
        let event = SwiftGeneratedSyntax.parse("event \(eventName)") {
            try EnumDeclSyntax("public enum \(raw: eventName): Sendable") {
                for event in stream.events {
                    if let dataType = event.dataType {
                        try EnumCaseDeclSyntax("case \(raw: event.swiftVaporCaseName)(\(raw: registry.swiftTypeReference(for: dataType)))")
                    } else {
                        try EnumCaseDeclSyntax("case \(raw: event.swiftVaporCaseName)")
                    }
                }
            }
        }
        let cases = stream.events.map { event in
            if event.dataType == nil {
                """
                case .\(event.swiftVaporCaseName):
                    GeneratedServerSentEvent(name: \(event.rawName.swiftVaporStringLiteral))
                """
            } else {
                """
                case let .\(event.swiftVaporCaseName)(data):
                    try GeneratedServerSentEvent(name: \(event.rawName.swiftVaporStringLiteral), data: data)
                """
            }
        }
        .joined(separator: "\n")
        let conformance = SwiftGeneratedSyntax.parse("event conformance \(eventName)") {
            try ExtensionDeclSyntax("extension \(raw: eventName): GeneratedServerSentEventConvertible") {
                try FunctionDeclSyntax(
                    """
                    public func generatedServerSentEvent() throws -> GeneratedServerSentEvent {
                        switch self {
                    \(raw: cases)
                        }
                    }
                    """,
                )
            }
        }
        return SwiftVaporSyntax.sourceFile(
            imports: importLines(for: [operation]),
            declarations: [DeclSyntax(event), DeclSyntax(conformance)],
        )
    }

    private func clientMessageTypeName(_ operation: ApiOperation) -> String {
        operation.swiftVaporClientMessageTypeName(moduleName: module.name, definitionName: definition.name)
    }

    private func serverMessageTypeName(_ operation: ApiOperation) -> String {
        operation.swiftVaporServerMessageTypeName(moduleName: module.name, definitionName: definition.name)
    }

    private func messageEnum(_ name: String, messages: [ApiChannelMessage]) -> EnumDeclSyntax {
        SwiftGeneratedSyntax.parse("channel message \(name)") {
            try EnumDeclSyntax("public enum \(raw: name): Sendable") {
                for message in messages {
                    if let dataType = message.dataType {
                        try EnumCaseDeclSyntax("case \(raw: message.swiftVaporCaseName)(\(raw: registry.swiftTypeReference(for: dataType)))")
                    } else {
                        try EnumCaseDeclSyntax("case \(raw: message.swiftVaporCaseName)")
                    }
                }
            }
        }
    }

    private func clientMessageFileSyntax(_ operation: ApiOperation, messages: [ApiChannelMessage]) -> SourceFileSyntax {
        let name = clientMessageTypeName(operation)
        let cases = messages.map { message in
            if let dataType = message.dataType {
                """
                case \(message.rawName.swiftVaporStringLiteral):
                    self = try .\(message.swiftVaporCaseName)(GeneratedChannelFrame.data(of: frame, as: \(registry.swiftTypeReference(for: dataType)).self))
                """
            } else {
                """
                case \(message.rawName.swiftVaporStringLiteral):
                    self = .\(message.swiftVaporCaseName)
                """
            }
        }
        .joined(separator: "\n")
        let conformance = SwiftGeneratedSyntax.parse("channel message conformance \(name)") {
            try ExtensionDeclSyntax("extension \(raw: name): GeneratedClientChannelMessage") {
                try InitializerDeclSyntax(
                    """
                    public init?(generatedChannelFrame frame: String) throws {
                        switch try GeneratedChannelFrame.type(of: frame) {
                    \(raw: cases)
                        default:
                            return nil
                        }
                    }
                    """,
                )
            }
        }
        return SwiftVaporSyntax.sourceFile(
            imports: importLines(for: [operation]),
            declarations: [DeclSyntax(messageEnum(name, messages: messages)), DeclSyntax(conformance)],
        )
    }

    private func serverMessageFileSyntax(_ operation: ApiOperation, messages: [ApiChannelMessage]) -> SourceFileSyntax {
        let name = serverMessageTypeName(operation)
        let cases = messages.map { message in
            if message.dataType == nil {
                """
                case .\(message.swiftVaporCaseName):
                    try GeneratedChannelFrame.encode(type: \(message.rawName.swiftVaporStringLiteral))
                """
            } else {
                """
                case let .\(message.swiftVaporCaseName)(data):
                    try GeneratedChannelFrame.encode(type: \(message.rawName.swiftVaporStringLiteral), data: data)
                """
            }
        }
        .joined(separator: "\n")
        let conformance = SwiftGeneratedSyntax.parse("channel message conformance \(name)") {
            try ExtensionDeclSyntax("extension \(raw: name): GeneratedServerChannelMessage") {
                try FunctionDeclSyntax(
                    """
                    public func generatedChannelFrame() throws -> String {
                        switch self {
                    \(raw: cases)
                        }
                    }
                    """,
                )
            }
        }
        return SwiftVaporSyntax.sourceFile(
            imports: importLines(for: [operation]),
            declarations: [DeclSyntax(messageEnum(name, messages: messages)), DeclSyntax(conformance)],
        )
    }

    private func initializer(
        properties: [(name: String, type: String)],
        defaultValue: ((name: String, type: String)) -> String? = { _ in nil },
    ) -> InitializerDeclSyntax {
        let parameters = properties.map { property in
            "\(property.name.swiftInitParameterName): \(property.type)\(defaultValue(property).map { " = \($0)" } ?? "")"
        }.joined(separator: ", ")
        let assignments = properties.map(\.name.swiftInitAssignment).joined(separator: "\n")
        return SwiftGeneratedSyntax.parse("request initializer") {
            try InitializerDeclSyntax(
                """
                public init(\(raw: parameters)) {
                \(raw: assignments)
                }
                """,
            )
        }
    }

    private func serviceFileSyntax() -> SourceFileSyntax {
        let service = SwiftGeneratedSyntax.parse("service \(serviceName)") {
            try ProtocolDeclSyntax("public protocol \(raw: serviceName): Sendable") {
                for operation in routableOperations {
                    try FunctionDeclSyntax(
                        "func \(raw: operation.swiftVaporOperationName)(_ request: \(raw: operation.swiftVaporRequestTypeName(moduleName: module.name, definitionName: definition.name))\(raw: messagesParameter(operation))) async throws -> \(raw: responseType(operation))",
                    )
                }
            }
        }
        let notImplemented = SwiftGeneratedSyntax.parse("not implemented service \(serviceName)") {
            try StructDeclSyntax("public struct NotImplemented\(raw: serviceName): \(raw: serviceName)") {
                try InitializerDeclSyntax("public init() {}")
                for operation in routableOperations {
                    try FunctionDeclSyntax(
                        """
                        public func \(raw: operation.swiftVaporOperationName)(_: \(raw: operation.swiftVaporRequestTypeName(moduleName: module.name, definitionName: definition.name))\(raw: messagesParameter(operation, named: false))) async throws -> \(raw: responseType(operation)) {
                            throw Abort(.notImplemented)
                        }
                        """,
                    )
                }
            }
        }
        return SwiftVaporSyntax.sourceFile(
            imports: importLines(for: routableOperations),
            declarations: [DeclSyntax(service), DeclSyntax(notImplemented)],
        )
    }

    private func controllerFileSyntax() -> SourceFileSyntax {
        let routeRegistrations = definition.operations.flatMap(routeRegistrations).joined(separator: "\n")
        let skippedRoutes = definition.operations.compactMap(skippedRouteComment).joined(separator: "\n")
        let controller = SwiftGeneratedSyntax.parse("controller \(controllerName)") {
            try StructDeclSyntax("public struct \(raw: controllerName): Sendable") {
                try VariableDeclSyntax("private let service: any \(raw: serviceName)")
                try VariableDeclSyntax("private let security: any GeneratedSecurityMiddleware")
                try InitializerDeclSyntax(
                    """
                    public init(service: any \(raw: serviceName), security: any GeneratedSecurityMiddleware) {
                        self.service = service
                        self.security = security
                    }
                    """,
                )
                try FunctionDeclSyntax(
                    """
                    public func register(routes: RoutesBuilder) throws {
                    \(raw: routeRegistrations)
                    \(raw: skippedRoutes)
                    }
                    """,
                )
                for operation in routableOperations {
                    routeMethodDeclaration(operation)
                }
            }
        }
        return SwiftVaporSyntax.sourceFile(
            imports: importLines(for: routableOperations),
            declarations: [DeclSyntax(controller)],
        )
    }

    /// The incoming client messages of a message-channel operation, after the request.
    private func messagesParameter(_ operation: ApiOperation, named: Bool = true) -> String {
        guard operation.response.messageChannel != nil else {
            return ""
        }
        return ", messages\(named ? "" : " _"): AsyncThrowingStream<\(clientMessageTypeName(operation)), any Error>"
    }

    private var routableOperations: [ApiOperation] {
        definition.operations.filter(\.isSwiftVaporRoutable)
    }

    private func importLines(for operations: [ApiOperation]) -> [String] {
        let baseImports = [
            ApiImport(stringLiteral: "Foundation"),
            ApiImport(stringLiteral: "Vapor")
        ]
        let baseImportNames = Set(baseImports.map(\.name))
        let extraImports = Set(packageImports + operations.flatMap(\.swiftVaporImports))
            .filter { !baseImportNames.contains($0.name) }
            .sorted()
        return (baseImports + extraImports).map(\.swiftVaporImportLine)
    }

    private func requestConformanceClause(_ operation: ApiOperation) -> String {
        operation.request.isSwiftVaporSendable ? ": Sendable" : ""
    }

    private func routeRegistrations(_ operation: ApiOperation) -> [String] {
        guard let segments = routeSegments(operation) else {
            return []
        }
        // The route collects its body itself, up to the application's limit, which is not known here.
        let body = operation.request.swiftVaporBodyLimit == nil ? "" : ", body: .stream"
        let method = operation.swiftVaporOperationName
        // A bare `self` is the controller, with or without backticks.
        let handler = method == .selfProperty ? "self.\(method)" : method
        let names = routes.parameterNames(of: operation)

        // The arguments of `routes.on` for the operation's path, with the given text in place of some parameters.
        func arguments(fixedTexts: [String?]) -> String {
            let components = zip(segments, fixedTexts).map { segment, fixedText in
                switch segment {
                    case let .literal(encoded): ".constant(\(vaporPathText(encoded)))"
                    case let .placeholder(name): fixedText.map { ".constant(\(vaporPathText($0)))" }
                    ?? ".parameter(\(names[name, default: name].swiftVaporStringLiteral))"
                }
            }
            return ([".\(operation.method.httpMethod)"] + components).joined(separator: ", ") + body
        }

        let ownRoute = "        routes.on(\(arguments(fixedTexts: segments.map { _ in nil })), use: \(handler))"
        return [ownRoute] + routes.additionalPaths(of: operation).map { fixedTexts in
            // Vapor only sets the parameters that are in the path of the route.
            let values = zip(segments, fixedTexts).compactMap { segment, fixedText in
                fixedText.map { text in
                    let name = segment.placeholderName ?? ""
                    return "            req.parameters.set(\(names[name, default: name].swiftVaporStringLiteral), to: \(vaporPathText(text)))"
                }
            }
            return """
                    // Vapor's router stops at a fixed segment and does not try the parameter in its place.
                    routes.on(\(arguments(fixedTexts: fixedTexts))) { req in
            \(values.joined(separator: "\n"))
                        return try await self.\(method)(req: req)
                    }
            """
        }
    }

    /// A Swift literal of the path text. Vapor compares the path of a request without decoding it, except for `;`.
    private func vaporPathText(_ encoded: String) -> String {
        encoded.replacingOccurrences(of: "%3B", with: ";").swiftVaporStringLiteral
    }

    private func routeMethodDeclaration(_ operation: ApiOperation) -> FunctionDeclSyntax {
        let properties = requestProperties(operation)
        let propertyBindings = localBindings(for: properties.map(\.name))
        let paramLines = zip(operation.expandedParameters, propertyBindings.prefix(operation.expandedParameters.count))
            .map { parameterDecodeLine($0, of: operation, localName: $1.localName) }
        let bodyLines = requestBodyDecodeLines(operation, localName: propertyBindings.first { $0.propertyName == "body" }?.localName ?? "body")
        let lastEventIdLines = lastEventIdDecodeLines(
            operation,
            localName: propertyBindings.first { $0.propertyName == Self.lastEventIdPropertyName }?.localName,
        )
        let requestName = operation.swiftVaporRequestTypeName(moduleName: module.name, definitionName: definition.name)
        let serviceRequestSource = if properties.isEmpty {
            "\(requestName)()"
        } else {
            """
            \(requestName)(
            \(propertyBindings.map { binding in "            \(binding.propertyName): \(binding.localName)" }.joined(separator: ",\n"))
                    )
            """
        }
        let securityLines = securityLines(operation)
        let responseLine = responseEncodeLine(operation)
        let channelLines = messageChannelLines(operation)
        let messagesArgument = channelLines.isEmpty ? "" : ", messages: \(Self.messageChannelLocalName).clientMessages"

        let collectLines = operation.request.swiftVaporBodyLimit.map {
            ["        try await GeneratedBodyReader.collect(req, limit: req.application.generatedBodyLimits.\($0))"]
        } ?? []

        let body = (channelLines + collectLines + requestHeadersLines(operation) + securityLines + requestTargetLines(operation) + paramLines + bodyLines + lastEventIdLines + [
            "        let serviceRequest = \(serviceRequestSource)",
            "        let serviceResponse = try await self.service.\(operation.swiftVaporOperationName)(serviceRequest\(messagesArgument))",
            "        return \(responseLine)"
        ])
        .joined(separator: "\n")
        return SwiftGeneratedSyntax.parse("route method \(operation.swiftVaporOperationName)") {
            try FunctionDeclSyntax(
                """
                private func \(raw: operation.swiftVaporOperationName)(req: Request) async throws -> Response {
                \(raw: body)
                }
                """,
            )
        }
    }

    private func parameterDecodeLine(_ parameter: ApiParameter, of operation: ApiOperation, localName: String) -> String {
        let rawValue = parameterRawValueExpression(parameter, of: operation)
        let parser = parserExpression(parameter: parameter, rawValue: rawValue)
        return "        let \(localName) = \(parser)"
    }

    private func requestBodyDecodeLines(_ operation: ApiOperation, localName: String = "body") -> [String] {
        switch operation.request {
            case .none:
                return []
            case let .json(type):
                guard let type else {
                    return []
                }
                return ["        let \(localName) = try GeneratedBodyReader.json(\(registry.swiftTypeReference(for: type)).self, from: req)"]
            case let .binary(mimeType):
                return ["        let \(localName) = try GeneratedBodyReader.data(from: req, expectedContentType: \(mimeType.swiftVaporStringLiteral))"]
            case .file:
                return ["        let \(localName) = try GeneratedBodyReader.data(from: req)"]
            case let .multiPart(parts):
                let multipartType = operation.swiftVaporMultipartTypeName(moduleName: module.name, definitionName: definition.name)
                let mapLines = parts.map { part -> String in
                    let name = part.swiftVaporStringLiteral
                    guard operation.repeatedMultipartParts.contains(part) else {
                        return "            \(part.swiftPropertyName): multipartForm.part(\(name))"
                    }
                    let maximum = operation.maxMultipartParts[part].map { ", maximum: \($0)" } ?? ""
                    return "            \(part.swiftPropertyName): try multipartForm.parts(\(name)\(maximum))"
                }
                .joined(separator: ",\n")
                return [
                    "        let multipartForm = try GeneratedMultipartForm(request: req)",
                    """
                            let \(localName) = \(multipartType)(
                    \(mapLines)
                            )
                    """
                ]
        }
    }

    private func multipartBodyDeclarations(_ operation: ApiOperation) -> [DeclSyntax] {
        guard case let .multiPart(parts) = operation.request else {
            return []
        }

        let multipartType = operation.swiftVaporMultipartTypeName(moduleName: module.name, definitionName: definition.name)
        let properties = parts.map { part in
            (name: part.swiftPropertyName, type: operation.repeatedMultipartParts.contains(part) ? "[GeneratedMultipartPart]" : "GeneratedMultipartPart?")
        }
        let multipart = SwiftGeneratedSyntax.parse("multipart body \(multipartType)") {
            try StructDeclSyntax("public struct \(raw: multipartType): Sendable") {
                for property in properties {
                    try VariableDeclSyntax("public var \(raw: property.name): \(raw: property.type)")
                }
                initializer(properties: properties) { $0.type.hasPrefix("[") ? "[]" : "nil" }
            }
        }
        return [DeclSyntax(multipart)]
    }

    private func requestProperties(_ operation: ApiOperation) -> [(name: String, type: String)] {
        var properties = operation.expandedParameters.map { parameter in
            let optional = parameter.isRequired || parameter.swiftVaporDefaultExpression(registry: registry) != nil ? "" : "?"
            return (name: parameter.propertyName, type: "\(parameter.dataType.swiftVaporType(registry: registry))\(optional)")
        }

        switch operation.request {
            case let .json(type):
                if let type {
                    properties.append((name: "body", type: registry.swiftTypeReference(for: type)))
                }
            case .binary,
                 .file:
                properties.append((name: "body", type: "Data"))
            case .multiPart:
                properties.append((name: "body", type: operation.swiftVaporMultipartTypeName(moduleName: module.name, definitionName: definition.name)))
            case .none:
                break
        }

        if operation.response.eventStream?.resumable == true {
            properties.append((name: Self.lastEventIdPropertyName, type: "String?"))
        }

        return properties
    }

    static let lastEventIdPropertyName = "lastEventId"

    private func lastEventIdDecodeLines(_ operation: ApiOperation, localName: String?) -> [String] {
        guard operation.response.eventStream?.resumable == true, let localName else {
            return []
        }
        return ["        let \(localName) = GeneratedRequestValueParser.optionalString(\(Self.requestHeadersLocalName)[\"Last-Event-ID\"])"]
    }

    static let messageChannelLocalName = "messageChannel"

    /// Message channels decode headers carried as subprotocols before security and parameters read them.
    private func messageChannelLines(_ operation: ApiOperation) -> [String] {
        guard operation.response.messageChannel != nil else {
            return []
        }
        let types = "\(clientMessageTypeName(operation)), \(serverMessageTypeName(operation))"
        return ["        let \(Self.messageChannelLocalName) = try GeneratedMessageChannel<\(types)>(request: req)"]
    }

    private func localBindings(for propertyNames: [String]) -> [(propertyName: String, localName: String)] {
        var usedNames: Set = [
            .selfProperty,
            Self.messageChannelLocalName,
            "multipartForm",
            "req",
            Self.requestHeadersLocalName,
            Self.requestQueryLocalName,
            "securityRequest",
            "serviceRequest",
            "serviceResponse"
        ]
        return propertyNames.map { propertyName in
            let localName = uniqueLocalName(baseName: propertyName, usedNames: usedNames)
            usedNames.insert(localName)
            return (propertyName: propertyName, localName: localName)
        }
    }

    private func uniqueLocalName(baseName: String, usedNames: Set<String>) -> String {
        guard usedNames.contains(baseName) else {
            return baseName
        }

        let unescapedBaseName = baseName.swiftVaporUnescapedIdentifier
        var index = 0
        var candidate = "\(unescapedBaseName)Value".swiftPropertyName
        while usedNames.contains(candidate) {
            index += 1
            candidate = "\(unescapedBaseName)Value\(index)".swiftPropertyName
        }
        return candidate
    }

    private func parserExpression(parameter: ApiParameter, rawValue: String) -> String {
        let defaultExpression = parameter.swiftVaporDefaultExpression(registry: registry)
        let required = parameter.isRequired && defaultExpression == nil
        // Reading any query value can fail; the parsers below that never throw need `try` only for that.
        let throwing = parameter.location == .query ? "try " : ""
        let parsed: String = switch parameter.dataType {
            case .string:
                required
                    ? "try GeneratedRequestValueParser.requiredString(\(rawValue), name: \(parameter.rawName.swiftVaporStringLiteral))"
                    : "\(throwing)GeneratedRequestValueParser.optionalString(\(rawValue))"
            case .stringArray:
                required
                    ? "try GeneratedRequestValueParser.requiredStringArray(\(rawValue), name: \(parameter.rawName.swiftVaporStringLiteral))"
                    : "\(throwing)GeneratedRequestValueParser.optionalStringArray(\(rawValue))"
            case .date:
                required
                    ? "try GeneratedRequestValueParser.requiredDateOnly(\(rawValue), name: \(parameter.rawName.swiftVaporStringLiteral))"
                    : "try GeneratedRequestValueParser.optionalDateOnly(\(rawValue), name: \(parameter.rawName.swiftVaporStringLiteral))"
            case .time:
                required
                    ? "try GeneratedRequestValueParser.requiredTime(\(rawValue), name: \(parameter.rawName.swiftVaporStringLiteral))"
                    : "try GeneratedRequestValueParser.optionalTime(\(rawValue), name: \(parameter.rawName.swiftVaporStringLiteral))"
            case .dateTime:
                required
                    ? "try GeneratedRequestValueParser.requiredDate(\(rawValue), name: \(parameter.rawName.swiftVaporStringLiteral))"
                    : "try GeneratedRequestValueParser.optionalDate(\(rawValue), name: \(parameter.rawName.swiftVaporStringLiteral))"
            case .stringEnumValue:
                rawEnumParser("StringRawEnum", parameter: parameter, rawValue: rawValue, required: required)
            case .stringEnumArray:
                rawEnumParser("StringRawEnumArray", parameter: parameter, rawValue: rawValue, required: required)
            case .intEnumValue:
                rawEnumParser("IntRawEnum", parameter: parameter, rawValue: rawValue, required: required)
            case .intEnumArray:
                rawEnumParser("IntRawEnumArray", parameter: parameter, rawValue: rawValue, required: required)
            default:
                if parameter.dataType.isSwiftVaporArray {
                    required
                        ?
                        "try GeneratedRequestValueParser.requiredArray(\(rawValue), name: \(parameter.rawName.swiftVaporStringLiteral), as: \(parameter.dataType.swiftVaporType(registry: registry).dropArraySyntax).self)"
                        :
                        "try GeneratedRequestValueParser.optionalArray(\(rawValue), name: \(parameter.rawName.swiftVaporStringLiteral), as: \(parameter.dataType.swiftVaporType(registry: registry).dropArraySyntax).self)"
                } else {
                    required
                        ? "try GeneratedRequestValueParser.required(\(rawValue), name: \(parameter.rawName.swiftVaporStringLiteral), as: \(parameter.dataType.swiftVaporType(registry: registry)).self)"
                        : "try GeneratedRequestValueParser.optional(\(rawValue), name: \(parameter.rawName.swiftVaporStringLiteral), as: \(parameter.dataType.swiftVaporType(registry: registry)).self)"
                }
        }

        if let defaultExpression {
            return "(\(parsed)) ?? \(defaultExpression)"
        }
        return parsed
    }

    private func rawEnumParser(_ parserName: String, parameter: ApiParameter, rawValue: String, required: Bool) -> String {
        let method = required ? "required\(parserName)" : "optional\(parserName)"
        return "try GeneratedRequestValueParser.\(method)(\(rawValue), name: \(parameter.rawName.swiftVaporStringLiteral), as: \(parameter.dataType.swiftVaporType(registry: registry).dropArraySyntax).self)"
    }

    private func parameterRawValueExpression(_ parameter: ApiParameter, of operation: ApiOperation) -> String {
        switch parameter.location {
            case .path:
                "req.parameters.get(\(routes.parameterNames(of: operation)[parameter.rawName, default: parameter.rawName].swiftVaporStringLiteral))"
            case .query:
                "\(Self.requestQueryLocalName).value(\(parameter.rawName.swiftVaporStringLiteral))"
            case .header:
                "\(Self.requestHeadersLocalName)[\(parameter.rawName.swiftVaporStringLiteral)]"
            case .cookie:
                "\(Self.requestHeadersLocalName).cookies[\(parameter.rawName.swiftVaporStringLiteral)]"
        }
    }

    static let requestHeadersLocalName = "requestHeaders"
    static let requestQueryLocalName = "requestQuery"

    /// Security and the parameters read headers and cookies from the same `GeneratedRequestHeaders`. Operations that
    /// read neither skip building it: it copies every header and parses cookies.
    private func requestHeadersLines(_ operation: ApiOperation) -> [String] {
        let readsHeaders = operation.expandedParameters.contains { $0.location == .header || $0.location == .cookie }
            || operation.response.eventStream?.resumable == true
        guard operation.security != .unsecured || readsHeaders else {
            return []
        }
        return ["        let \(Self.requestHeadersLocalName) = try GeneratedRequestHeaders(request: req)"]
    }

    private func requestTargetLines(_ operation: ApiOperation) -> [String] {
        let locations = Set(operation.expandedParameters.map(\.location))
        return (locations.contains(.path) ? ["        try GeneratedRequestEncoding.validate(req.url.path)"] : [])
            + (locations.contains(.query) ? ["        let \(Self.requestQueryLocalName) = try GeneratedRequestQuery(request: req)"] : [])
    }

    private func securityLines(_ operation: ApiOperation) -> [String] {
        let securityRequest = "        let securityRequest = GeneratedSecurityRequest(request: req, headers: \(Self.requestHeadersLocalName), operationID: \(operationID(operation).swiftVaporStringLiteral))"
        return switch operation.security {
            case .secured:
                [securityRequest, "        try await self.security.requireAuthorization(securityRequest)"]
            case .optional:
                [securityRequest, "        try await self.security.authorizeOptional(securityRequest)"]
            case .unsecured:
                []
        }
    }

    private func responseEncodeLine(_ operation: ApiOperation) -> String {
        let statusCodes = "[\(validStatusCodes(operation).map(String.init).joined(separator: ", "))]"
        return switch operation.response {
            case .none:
                "try GeneratedResponseEncoder.empty(serviceResponse, validStatusCodes: \(statusCodes))"
            case .json:
                "try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: \(statusCodes))"
            case let .binary(mimeType):
                "try GeneratedResponseEncoder.binary(serviceResponse, contentType: \(mimeType.swiftVaporStringLiteral), validStatusCodes: \(statusCodes))"
            case .eventStream:
                "try GeneratedResponseEncoder.eventStream(serviceResponse, request: req, validStatusCodes: \(statusCodes))"
            case .messageChannel:
                "\(Self.messageChannelLocalName).upgrade(serverMessages: serviceResponse)"
        }
    }

    private func validStatusCodes(_ operation: ApiOperation) -> [Int] {
        operation.acceptableStatuses
    }

    private func responseType(_ operation: ApiOperation) -> String {
        switch operation.response {
            case .none:
                "GeneratedResponse<Void>"
            case .binary:
                "GeneratedResponse<Data>"
            case let .json(type):
                "GeneratedResponse<\(type.map { registry.swiftTypeReference(for: $0) } ?? "Void")>"
            case let .eventStream(stream):
                "GeneratedResponse<AsyncThrowingStream<\(stream.resumable ? "StreamMessage<\(eventTypeName(operation))>" : eventTypeName(operation)), any Error>>"
            case .messageChannel:
                "AsyncThrowingStream<\(serverMessageTypeName(operation)), any Error>"
        }
    }

    private func routeSegments(_ operation: ApiOperation) -> [ApiRoutePath.Piece]? {
        switch operation.path {
            case let .relative(path):
                Array(ApiRoutePath(path).segments.joined())
            case .absolute:
                nil
            case .runtime:
                nil
        }
    }

    private func skippedRouteComment(_ operation: ApiOperation) -> String? {
        guard routeSegments(operation) == nil else {
            return nil
        }
        let reason = switch operation.path {
            case .absolute:
                "absolute paths cannot be registered by a backend."
            case .runtime:
                "runtime paths cannot be registered by a backend."
            case .relative:
                "invalid paths cannot be registered by a backend."
        }
        return "        // Skipped \(operation.swiftVaporOperationName): \(reason)"
    }

    private func operationID(_ operation: ApiOperation) -> String {
        [module.name, definition.name, operation.name].filter { !$0.isEmpty }.joined(separator: ".")
    }
}

private extension ApiParameter {
    func swiftVaporDefaultExpression(registry: SwiftVaporTypeRegistry) -> String? {
        if isRequiredPredefinedApiKey {
            return nil
        }
        return dataType.swiftVaporDefaultExpression(registry: registry)
    }

    private var isRequiredPredefinedApiKey: Bool {
        guard isRequired,
              propertyName == "apiKey",
              rawName == "Authorization",
              location == .header,
              case let .string(defaultValue) = dataType else {
            return false
        }
        return defaultValue == ""
    }
}

private extension ApiOperation {
    var swiftVaporImports: [ApiImport] {
        let bodyImports = ([request.dataType].compactMap(\.self) + response.dataTypes)
            .flatMap(\.swiftVaporImports)
        let parameterImports = expandedParameters.compactMap(\.swiftVaporDeclaredDataType)
            .flatMap(\.swiftVaporImports)
        return extraImports + bodyImports + parameterImports
    }
}

private extension ApiParameter.DataType {
    func swiftVaporDefaultExpression(registry: SwiftVaporTypeRegistry) -> String? {
        switch self {
            case let .bool(value):
                value.map(String.init)
            case let .boolArray(value):
                value.map { "[\($0.map(String.init).joined(separator: ", "))]" }
            case let .string(value):
                value?.swiftVaporStringLiteral
            case let .stringArray(value):
                value.map { "[\($0.map(\.swiftVaporStringLiteral).joined(separator: ", "))]" }
            case let .stringEnumValue(type, value):
                value.map { value in
                    type.swiftVaporStringEnumCase(for: value)
                        ?? "(try GeneratedRequestValueParser.requiredStringRawEnum(\(value.swiftVaporStringLiteral), name: \"default\", as: \(registry.swiftTypeReference(for: type)).self))"
                }
            case let .stringEnumArray(type, value):
                value.map { values in
                    let expressions = values.map { value in
                        type.swiftVaporStringEnumCase(for: value)
                            ?? "try GeneratedRequestValueParser.requiredStringRawEnum(\(value.swiftVaporStringLiteral), name: \"default\", as: \(registry.swiftTypeReference(for: type)).self)"
                    }
                    return "[\(expressions.joined(separator: ", "))]"
                }
            case let .intEnumValue(type, value):
                value.map { value in
                    type.swiftVaporIntEnumCase(for: value)
                        ?? "(try GeneratedRequestValueParser.requiredIntRawEnum(\(String(value).swiftVaporStringLiteral), name: \"default\", as: \(registry.swiftTypeReference(for: type)).self))"
                }
            case let .intEnumArray(type, value):
                value.map { values in
                    let expressions = values.map { value in
                        type.swiftVaporIntEnumCase(for: value)
                            ?? "try GeneratedRequestValueParser.requiredIntRawEnum(\(String(value).swiftVaporStringLiteral), name: \"default\", as: \(registry.swiftTypeReference(for: type)).self)"
                    }
                    return "[\(expressions.joined(separator: ", "))]"
                }
            case .date,
                 .dateTime,
                 .time:
                nil
            case .int,
                 .int16,
                 .int32,
                 .int64,
                 .uint,
                 .uint16,
                 .uint32,
                 .uint64,
                 .intArray,
                 .int16Array,
                 .int32Array,
                 .int64Array,
                 .uintArray,
                 .uint16Array,
                 .uint32Array,
                 .uint64Array:
                swiftVaporIntegerDefaultExpression
        }
    }

    private var swiftVaporIntegerDefaultExpression: String? {
        switch self {
            case let .int(value):
                value.map(String.init)
            case let .int16(value):
                value.map(String.init)
            case let .int32(value):
                value.map(String.init)
            case let .int64(value):
                value.map(String.init)
            case let .uint(value):
                value.map(String.init)
            case let .uint16(value):
                value.map(String.init)
            case let .uint32(value):
                value.map(String.init)
            case let .uint64(value):
                value.map(String.init)
            case let .intArray(value):
                value.map { "[\($0.map(String.init).joined(separator: ", "))]" }
            case let .int16Array(value):
                value.map { "[\($0.map(String.init).joined(separator: ", "))]" }
            case let .int32Array(value):
                value.map { "[\($0.map(String.init).joined(separator: ", "))]" }
            case let .int64Array(value):
                value.map { "[\($0.map(String.init).joined(separator: ", "))]" }
            case let .uintArray(value):
                value.map { "[\($0.map(String.init).joined(separator: ", "))]" }
            case let .uint16Array(value):
                value.map { "[\($0.map(String.init).joined(separator: ", "))]" }
            case let .uint32Array(value):
                value.map { "[\($0.map(String.init).joined(separator: ", "))]" }
            case let .uint64Array(value):
                value.map { "[\($0.map(String.init).joined(separator: ", "))]" }
            default:
                nil
        }
    }
}

private extension ApiTypeSchema {
    func swiftVaporStringEnumCase(for rawValue: String) -> String? {
        switch self {
            case let .reference(_, _, _, _, dataType):
                dataType?.swiftVaporStringEnumCase(for: rawValue)
            case let .stringEnum(_, values, _, _, _):
                values.first { $0.rawName == rawValue }
                    .map { ".\($0.name.swiftEnumValueDeclaration)" }
            default:
                nil
        }
    }

    func swiftVaporIntEnumCase(for rawValue: Int) -> String? {
        switch self {
            case let .reference(_, _, _, _, dataType):
                dataType?.swiftVaporIntEnumCase(for: rawValue)
            case let .intEnum(_, values, _, _):
                values.first { $0.rawValue == rawValue }
                    .map { ".\(swiftVaporIntCaseName($0))" }
            default:
                nil
        }
    }
}

private extension String {
    var dropArraySyntax: String {
        if hasPrefix("["), hasSuffix("]") {
            return String(dropFirst().dropLast())
        }
        return self
    }

    var swiftVaporUnescapedIdentifier: String {
        if hasPrefix("`"), hasSuffix("`"), count > 1 {
            return String(dropFirst().dropLast())
        }
        return self
    }
}
