import Foundation
import GeneratorBuilder
import GeneratorModels

struct KotlinSpringBootOperationEmitter {
    let module: ApiModule
    let definition: ApiService
    let options: KotlinSpringBootGeneratorOptions
    let packageName: String
    let importsProvider: (ApiTypeSchema?, String) -> Set<String>
    let parameterImportsProvider: (ApiParameter.DataType, String) -> Set<String>

    private var serviceName: String {
        definition.kotlinSpringBootServiceTypeName(moduleName: module.name)
    }

    private var controllerName: String {
        definition.kotlinSpringBootControllerTypeName(moduleName: module.name)
    }

    private var routableOperations: [ApiOperation] {
        definition.operations.filter { routePath($0.path) != nil }
    }

    func requestFiles() -> [KotlinSpringBootGeneratedTextFile] {
        routableOperations.map { operation in
            KotlinSpringBootGeneratedTextFile(
                relativePath: "src/main/kotlin/\(packageName.kotlinSpringBootPackagePath)/\(operation.kotlinSpringBootRequestTypeName(moduleName: module.name, definitionName: definition.name)).kt",
                contents: requestFileContents(operation),
            )
        }
    }

    func eventFiles() -> [KotlinSpringBootGeneratedTextFile] {
        routableOperations.compactMap { operation in
            operation.response.eventStream.map { stream in
                KotlinSpringBootGeneratedTextFile(
                    relativePath: "src/main/kotlin/\(packageName.kotlinSpringBootPackagePath)/\(eventTypeName(operation)).kt",
                    contents: eventFileContents(operation, stream: stream),
                )
            }
        }
    }

    func messageFiles() -> [KotlinSpringBootGeneratedTextFile] {
        routableOperations.flatMap { operation -> [KotlinSpringBootGeneratedTextFile] in
            guard let channel = operation.response.messageChannel else {
                return []
            }
            return [
                KotlinSpringBootGeneratedTextFile(
                    relativePath: "src/main/kotlin/\(packageName.kotlinSpringBootPackagePath)/\(clientMessageTypeName(operation)).kt",
                    contents: clientMessageFileContents(operation, messages: channel.clientMessages),
                ),
                KotlinSpringBootGeneratedTextFile(
                    relativePath: "src/main/kotlin/\(packageName.kotlinSpringBootPackagePath)/\(serverMessageTypeName(operation)).kt",
                    contents: serverMessageFileContents(operation, messages: channel.serverMessages),
                )
            ]
        }
    }

    func serviceFile() -> KotlinSpringBootGeneratedTextFile {
        KotlinSpringBootGeneratedTextFile(
            relativePath: "src/main/kotlin/\(packageName.kotlinSpringBootPackagePath)/\(serviceName).kt",
            contents: serviceFileContents(),
        )
    }

    func controllerFile() -> KotlinSpringBootGeneratedTextFile {
        KotlinSpringBootGeneratedTextFile(
            relativePath: "src/main/kotlin/\(packageName.kotlinSpringBootPackagePath)/\(controllerName).kt",
            contents: controllerFileContents(),
        )
    }

    private func requestFileContents(_ operation: ApiOperation) -> String {
        let requestName = operation.kotlinSpringBootRequestTypeName(
            moduleName: module.name, definitionName: definition.name,
        )
        let properties = requestProperties(operation)
        let imports = requestImports(operation, properties: properties)
        let declaration = KotlinSpringBootDataClass(
            name: requestName,
            properties: properties.map(\.property),
            isDataClass: !properties.isEmpty,
            includeGeneratedComment: false,
        )
        .toString()

        return KotlinSpringBootFileEmitter.render(
            packageName: packageName, imports: imports, body: declaration,
        )
    }

    private func eventTypeName(_ operation: ApiOperation) -> String {
        operation.kotlinSpringBootEventTypeName(moduleName: module.name, definitionName: definition.name)
    }

    private func eventFileContents(_ operation: ApiOperation, stream: ApiEventStream) -> String {
        let typeName = eventTypeName(operation)
        let classes = stream.events.map { event in
            let header = """
                @Serializable
                @SerialName(\(event.rawName.kotlinSpringBootStringLiteral))
            """
            guard let dataType = event.dataType else {
                return "\(header)\n    data object \(event.kotlinSpringBootTypeName) : \(typeName)"
            }
            let serializerAnnotation = dataType.usesDirectKotlinSpringBootByteArraySerializer
                ? "\n        @Serializable(with = ByteArrayBase64Serializer::class)"
                : ""
            return """
            \(header)
                data class \(event.kotlinSpringBootTypeName)(\(serializerAnnotation)
                    val data: \(dataType.kotlinSpringBootTypeName(options: options).declaration),
                ) : \(typeName)
            """
        }
        .joined(separator: "\n\n")
        let wireEvents = stream.events.map { event in
            let name = event.rawName.kotlinSpringBootStringLiteral
            guard let dataType = event.dataType else {
                return "is \(event.kotlinSpringBootTypeName) -> GeneratedWireEvent(\(name))"
            }
            let serializer = dataType.usesDirectKotlinSpringBootByteArraySerializer
                ? "ByteArrayBase64Serializer"
                : "serializer<\(dataType.kotlinSpringBootTypeName(options: options).declaration)>()"
            return "is \(event.kotlinSpringBootTypeName) -> GeneratedWireEvent(\(name), json.encodeToJsonElement(\(serializer), data))"
        }
        .joined(separator: "\n            ")
        var imports: Set = [
            "kotlinx.serialization.SerialName",
            "kotlinx.serialization.Serializable",
            "kotlinx.serialization.json.Json"
        ]
        imports.formUnion(runtimeImports(["GeneratedStreamEvent", "GeneratedWireEvent"]))
        for dataType in stream.events.compactMap(\.dataType) {
            imports.formUnion(importsProvider(dataType, packageName))
            imports.formUnion(dataType.kotlinSpringBootTypeName(options: options).imports)
            if dataType.usesDirectKotlinSpringBootByteArraySerializer {
                imports.formUnion(runtimeImports(["ByteArrayBase64Serializer"]))
            } else {
                imports.insert("kotlinx.serialization.serializer")
            }
        }
        let body = """
        @Serializable
        sealed interface \(typeName) : GeneratedStreamEvent {
        \(classes)

            override fun toWireEvent(json: Json): GeneratedWireEvent =
                when (this) {
                    \(wireEvents)
                }
        }
        """
        return KotlinSpringBootFileEmitter.render(
            packageName: packageName, imports: Array(imports), body: body,
        )
    }

    private func clientMessageTypeName(_ operation: ApiOperation) -> String {
        operation.kotlinSpringBootClientMessageTypeName(moduleName: module.name, definitionName: definition.name)
    }

    private func serverMessageTypeName(_ operation: ApiOperation) -> String {
        operation.kotlinSpringBootServerMessageTypeName(moduleName: module.name, definitionName: definition.name)
    }

    /// The nested message classes of a client or server message interface, in the shape of stream events.
    private func messageClasses(_ messages: [ApiChannelMessage], typeName: String) -> String {
        messages.map { message in
            let header = """
                @Serializable
                @SerialName(\(message.rawName.kotlinSpringBootStringLiteral))
            """
            guard let dataType = message.dataType else {
                return "\(header)\n    data object \(message.kotlinSpringBootTypeName) : \(typeName)"
            }
            let serializerAnnotation = dataType.usesDirectKotlinSpringBootByteArraySerializer
                ? "\n        @Serializable(with = ByteArrayBase64Serializer::class)"
                : ""
            return """
            \(header)
                data class \(message.kotlinSpringBootTypeName)(\(serializerAnnotation)
                    val data: \(dataType.kotlinSpringBootTypeName(options: options).declaration),
                ) : \(typeName)
            """
        }
        .joined(separator: "\n\n")
    }

    private func messageSerializer(_ dataType: ApiTypeSchema) -> String {
        dataType.usesDirectKotlinSpringBootByteArraySerializer
            ? "ByteArrayBase64Serializer"
            : "serializer<\(dataType.kotlinSpringBootTypeName(options: options).declaration)>()"
    }

    private func messageImports(_ messages: [ApiChannelMessage], runtimeTypes: [String]) -> [String] {
        var imports: Set = [
            "kotlinx.serialization.SerialName",
            "kotlinx.serialization.Serializable",
            "kotlinx.serialization.json.Json"
        ]
        imports.formUnion(runtimeImports(runtimeTypes))
        for dataType in messages.compactMap(\.dataType) {
            imports.formUnion(importsProvider(dataType, packageName))
            imports.formUnion(dataType.kotlinSpringBootTypeName(options: options).imports)
            if dataType.usesDirectKotlinSpringBootByteArraySerializer {
                imports.formUnion(runtimeImports(["ByteArrayBase64Serializer"]))
            } else {
                imports.insert("kotlinx.serialization.serializer")
            }
        }
        return Array(imports)
    }

    private func clientMessageFileContents(_ operation: ApiOperation, messages: [ApiChannelMessage]) -> String {
        let typeName = clientMessageTypeName(operation)
        let decodedMessages = messages.map { message in
            let name = message.rawName.kotlinSpringBootStringLiteral
            guard let dataType = message.dataType else {
                return "\(name) -> \(message.kotlinSpringBootTypeName)"
            }
            return "\(name) -> \(message.kotlinSpringBootTypeName)(json.decodeFromJsonElement(\(messageSerializer(dataType)), message.requireData()))"
        }
        .joined(separator: "\n                ")
        let body = """
        @Serializable
        sealed interface \(typeName) {
        \(messageClasses(messages, typeName: typeName))

            companion object : GeneratedClientMessageDecoder<\(typeName)> {
                override fun fromWireMessage(
                    message: GeneratedWireMessage,
                    json: Json,
                ): \(typeName)? =
                    when (message.type) {
                        \(decodedMessages)
                        else -> null
                    }
            }
        }
        """
        return KotlinSpringBootFileEmitter.render(
            packageName: packageName,
            imports: messageImports(messages, runtimeTypes: ["GeneratedClientMessageDecoder", "GeneratedWireMessage"]),
            body: body,
        )
    }

    private func serverMessageFileContents(_ operation: ApiOperation, messages: [ApiChannelMessage]) -> String {
        let typeName = serverMessageTypeName(operation)
        let wireMessages = messages.map { message in
            let name = message.rawName.kotlinSpringBootStringLiteral
            guard let dataType = message.dataType else {
                return "is \(message.kotlinSpringBootTypeName) -> GeneratedWireMessage(\(name))"
            }
            return "is \(message.kotlinSpringBootTypeName) -> GeneratedWireMessage(\(name), json.encodeToJsonElement(\(messageSerializer(dataType)), data))"
        }
        .joined(separator: "\n            ")
        let body = """
        @Serializable
        sealed interface \(typeName) : GeneratedServerMessage {
        \(messageClasses(messages, typeName: typeName))

            override fun toWireMessage(json: Json): GeneratedWireMessage =
                when (this) {
                    \(wireMessages)
                }
        }
        """
        return KotlinSpringBootFileEmitter.render(
            packageName: packageName,
            imports: messageImports(messages, runtimeTypes: ["GeneratedServerMessage", "GeneratedWireMessage"]),
            body: body,
        )
    }

    private func serviceFileContents() -> String {
        let methods = routableOperations.map { operation in
            "    suspend fun \(operation.kotlinSpringBootMethodName)\(serviceMethodSignature(operation))"
        }
        .joined(separator: "\n\n")

        let notImplementedMethods = routableOperations.map { operation in
            let signature = serviceMethodSignature(operation)
            guard operation.response.messageChannel == nil else {
                return """
                    override suspend fun \(operation.kotlinSpringBootMethodName)\(signature) = throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)
                """
            }
            return """
                override suspend fun \(operation.kotlinSpringBootMethodName)\(signature) =
                    throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)
            """
        }
        .joined(separator: "\n\n")

        let imports = serviceImports()
        let body = """
        interface \(serviceName) {
        \(methods)
        }

        @Fallback
        @Service
        class NotImplemented\(serviceName) : \(serviceName) {
        \(notImplementedMethods)
        }
        """
        return KotlinSpringBootFileEmitter.render(
            packageName: packageName, imports: imports, body: body,
        )
    }

    private func serviceMethodSignature(_ operation: ApiOperation) -> String {
        let requestName = operation.kotlinSpringBootRequestTypeName(
            moduleName: module.name, definitionName: definition.name,
        )
        guard operation.response.messageChannel != nil else {
            return "(request: \(requestName)): \(responseType(operation))"
        }
        return """
        (
                request: \(requestName),
                incoming: Flow<\(clientMessageTypeName(operation))>,
            ): Flow<\(serverMessageTypeName(operation))>
        """
    }

    private func controllerFileContents() -> String {
        let imports = controllerImports()
        let skippedRoutes = definition.operations.compactMap(skippedRouteComment).joined(separator: "\n")
        let declarations = [
            messageChannelRegistrationDeclaration(),
            parseBadRequestHelperDeclaration(),
            routableOperations.map(routeMethodDeclaration).joined(separator: "\n\n"),
            skippedRoutes
        ]
        .filter { !$0.isEmpty }
        .joined(separator: "\n\n")
        let securityDependency = requiresSecurity ? "\n    private val security: GeneratedSecurityMiddleware," : ""
        let eventStreamsDependency = hasEventStreams ? "\n    private val eventStreams: GeneratedEventStreamEncoder," : ""
        let messageChannelsDependency = hasMessageChannels ? "\n    private val messageChannels: GeneratedMessageChannels," : ""
        let supertype = hasMessageChannels ? " : WebSocketConfigurer" : ""
        let body = """
        @RestController
        class \(controllerName)(
            private val service: \(serviceName),\(securityDependency)\(eventStreamsDependency)\(messageChannelsDependency)
        )\(supertype) {
        \(declarations)
        }
        """
        return KotlinSpringBootFileEmitter.render(
            packageName: packageName, imports: imports, body: body,
        )
    }

    private func messageChannelRegistrationDeclaration() -> String {
        let registrations = routableOperations.compactMap { operation -> String? in
            guard operation.response.messageChannel != nil, let path = routePath(operation.path) else {
                return nil
            }
            return "        messageChannels.register(registry, \(path.kotlinSpringBootStringLiteral), \(clientMessageTypeName(operation)), ::\(operation.kotlinSpringBootMethodName))"
        }
        guard !registrations.isEmpty else {
            return ""
        }
        return """
            override fun registerWebSocketHandlers(registry: WebSocketHandlerRegistry) {
        \(registrations.joined(separator: "\n"))
            }
        """
    }

    /// The handshake of a message channel runs before the upgrade, from the runtime's `HandshakeInterceptor`, so
    /// security, parameter parsing and the service call keep the HTTP error responses of ordinary routes.
    private func messageChannelHandshakeDeclaration(_ operation: ApiOperation) -> String {
        Block {
            "    private suspend fun \(operation.kotlinSpringBootMethodName)("
            "        servletRequest: GeneratedHandshakeRequest,"
            "        incoming: Flow<\(clientMessageTypeName(operation))>,"
            "    ): Flow<\(serverMessageTypeName(operation))> {"
            securityArguments(operation).map { "        security.authorize(servletRequest, \($0))" } ?? ""
            handshakeServiceRequestDeclaration(operation)
            "        return service.\(operation.kotlinSpringBootMethodName)(serviceRequest, incoming)"
            "    }"
        }
        .toString()
    }

    private func handshakeServiceRequestDeclaration(_ operation: ApiOperation) -> String {
        let requestName = operation.kotlinSpringBootRequestTypeName(
            moduleName: module.name, definitionName: definition.name,
        )
        let arguments = operation.expandedParameters.map { parameter in
            let value = handshakeParameterExpression(parameter)
            let name = parameter.propertyName.kotlinSpringBootPropertyName
            guard value.contains("\n") else {
                return "\(name) = \(value),"
            }
            return "\(name) =\n\(value.prepad(1)),"
        }
        guard !arguments.isEmpty else {
            return "        val serviceRequest = \(requestName)()"
        }
        return Block {
            "        val serviceRequest ="
            "            \(requestName)("
            NodeList(arguments.map { $0.prepad(4) as any Node })
            "            )"
        }
        .toString()
    }

    /// Reads a parameter from the handshake request like Spring MVC binds it: missing required parameters and values
    /// that do not parse answer `400 Bad Request`.
    private func handshakeParameterExpression(_ parameter: ApiParameter) -> String {
        let name = parameter.rawName.kotlinSpringBootStringLiteral
        let isArray = parameter.dataType.kotlinSpringBootTypeName(options: options).declaration.hasPrefix("List<")
        let conversion = handshakeParameterConversion(parameter.dataType)
        let parse: (String) -> String = { value in
            conversion.map { "GeneratedHandshakeRequest.parse(\(name)) { \($0.replacingOccurrences(of: "$0", with: value)) }" } ?? value
        }
        if parameter.location == .path {
            return parse("servletRequest.pathVariable(\(name))\(isArray ? ".split(',')" : "")")
        }
        let raw = switch (parameter.location, isArray) {
            case (.header, false):
                "servletRequest.getHeader(\(name))"
            case (.header, true):
                "servletRequest.headerValues(\(name))"
            case (_, false):
                "servletRequest.getParameter(\(name))"
            case (_, true):
                "servletRequest.parameterValues(\(name))"
        }
        let value = conversion == nil ? raw : "\(raw)?.let { \(parse("it")) }"
        if let defaultValue = parameterDefaultValue(parameter) {
            return "\(value) ?: \(defaultValue)"
        }
        guard parameter.isRequired else {
            return value
        }
        return """
        GeneratedHandshakeRequest.required(
            \(name),
            \(value),
        )
        """
    }

    /// Converts a raw parameter value, `$0`, to the parameter's Kotlin type; nil for strings, which need no conversion.
    private func handshakeParameterConversion(_ dataType: ApiParameter.DataType) -> String? {
        let element: String? = switch dataType {
            case .string,
                 .stringArray:
                nil
            case .bool,
                 .boolArray:
                "$0.toBooleanStrict()"
            case .int,
                 .int32,
                 .intArray,
                 .int32Array:
                "$0.toInt()"
            case .int16,
                 .int16Array:
                "$0.toShort()"
            case .int64,
                 .int64Array:
                "$0.toLong()"
            case .uint,
                 .uint32,
                 .uintArray,
                 .uint32Array:
                "$0.toUInt()"
            case .uint16,
                 .uint16Array:
                "$0.toUShort()"
            case .uint64,
                 .uint64Array:
                "$0.toULong()"
            case let .stringEnumValue(type, _),
                 let .stringEnumArray(type, _):
                "\(type.kotlinSpringBootTypeName(options: options).declaration).fromValue($0)"
            case let .intEnumValue(type, _),
                 let .intEnumArray(type, _):
                "\(type.kotlinSpringBootTypeName(options: options).declaration).fromValue($0.toInt())"
            case .dateTime:
                "Instant.parse($0)"
            case .date:
                "LocalDate.parse($0)"
            case .time:
                "LocalTime.parse($0)"
        }
        guard let element else {
            return nil
        }
        guard dataType.kotlinSpringBootTypeName(options: options).declaration.hasPrefix("List<") else {
            return element
        }
        return "$0.map { \(element.replacingOccurrences(of: "$0", with: "it")) }"
    }

    private func routeMethodDeclaration(_ operation: ApiOperation) -> String {
        guard let path = routePath(operation.path) else {
            return skippedRouteComment(operation) ?? ""
        }
        if operation.response.messageChannel != nil {
            return messageChannelHandshakeDeclaration(operation)
        }

        let parameters = controllerParameters(operation)
        let parameterDeclaration = controllerParameterDeclaration(parameters)
        let serviceRequest = serviceRequestDeclaration(operation)
        let securityArguments = securityArguments(operation)
        let annotations = (securityArguments.map { "@GeneratedSecuredOperation(\($0))\n" } ?? "")
            + routeAnnotation(operation: operation, path: path)
        let responseLine = responseEncodeLine(operation)

        return Block {
            annotations.prepad(1)
            "    suspend fun \(operation.kotlinSpringBootMethodName)\(parameterDeclaration): \(controllerReturnType(operation)) {"
            securityArguments.map { "        security.authorize(servletRequest, \($0))" } ?? ""
            serviceRequest
            "        val serviceResponse = service.\(operation.kotlinSpringBootMethodName)(serviceRequest)"
            "        return \(responseLine)"
            "    }"
        }
        .toString()
    }

    private func skippedRouteComment(_ operation: ApiOperation) -> String? {
        guard routePath(operation.path) == nil else {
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
        return "    // Skipped \(operation.kotlinSpringBootMethodName): \(reason)"
    }

    private func controllerParameterDeclaration(_ parameters: [String]) -> String {
        if parameters.count == 1,
           let parameter = parameters.first,
           !parameter.contains("@") {
            return "(\(parameter))"
        }
        let renderedParameters = parameters
            .map { $0.kotlinSpringBootAppendingCommaToLastLine().prepad(2) }
            .joined(separator: "\n")
        return """
        (
        \(renderedParameters)
            )
        """
    }

    private func routeAnnotation(operation: ApiOperation, path: String) -> String {
        let annotationName =
            switch operation.method {
                case .get:
                    "GetMapping"
                case .post:
                    "PostMapping"
                case .put:
                    "PutMapping"
                case .patch:
                    "PatchMapping"
                case .delete:
                    "DeleteMapping"
            }
        var arguments = [path.kotlinSpringBootStringLiteral]
        if let consumes = consumesValue(operation.request) {
            arguments.append("consumes = [\(consumes)]")
        }
        if let produces = producesValue(operation.response) {
            arguments.append("produces = [\(produces)]")
        }
        let singleLine = "@\(annotationName)(\(arguments.joined(separator: ", ")))"
        guard singleLine.count > 140 else {
            return singleLine
        }
        return Block {
            "@\(annotationName)("
            Indentation {
                NodeList(arguments.map { "\($0)," as any Node })
            }
            ")"
        }
        .toString()
    }

    private func controllerParameters(_ operation: ApiOperation) -> [String] {
        var parameters = ["servletRequest: HttpServletRequest"]
        parameters.append(contentsOf: operation.expandedParameters.map(controllerParameter))
        switch operation.request {
            case .json(nil),
                 .none:
                break
            case .json:
                parameters.append("@RequestBody body: ByteArray")
            case .binary,
                 .file:
                parameters.append("@RequestBody(required = false) body: ByteArray = ByteArray(0)")
            case let .multiPart(parts):
                parameters.append(
                    contentsOf: parts.map { part in
                        // A Kotlin `List<Part>` parameter compiles to `List<? extends Part>`, which Spring does not bind.
                        let type = operation.repeatedMultipartParts.contains(part) ? "List<@JvmSuppressWildcards Part>?" : "Part?"
                        return "@RequestPart(\(part.kotlinSpringBootStringLiteral), required = false) \(part.kotlinSpringBootPropertyName): \(type)"
                    },
                )
        }
        if operation.response.eventStream?.resumable == true {
            parameters.append("@RequestHeader(\"Last-Event-ID\", required = false) lastEventId: String? = null")
        }
        return parameters
    }

    private func controllerParameter(_ parameter: ApiParameter) -> String {
        if parameter.isGeneratedRequiredAuthorizationHeader {
            // Optional here, so that a request without it reaches the security middleware, which decides its status.
            return "@RequestHeader(\(parameter.rawName.kotlinSpringBootStringLiteral), required = false) \(parameter.propertyName.kotlinSpringBootPropertyName): String?"
        }
        let propertyName = parameter.propertyName.kotlinSpringBootPropertyName
        let typeName = parameter.dataType.kotlinSpringBootBindingTypeName(options: options)
        let defaultValue = parameter.dataType.kotlinSpringBootBindingDefaultValue(options: options)
        let nullable = parameter.isRequired || defaultValue != nil ? "" : "?"
        let typeDeclaration = "\(typeName.declaration)\(nullable)"
        let required = parameter.isRequired && defaultValue == nil ? "" : ", required = false"
        let defaultDeclaration =
            defaultValue.map { " = \($0)" } ?? (!parameter.isRequired ? " = null" : "")

        switch parameter.location {
            case .path:
                return
                    "@PathVariable(\(parameter.rawName.kotlinSpringBootStringLiteral)) \(propertyName): \(typeDeclaration)\(defaultDeclaration)"
            case .query:
                return
                    "@RequestParam(\(parameter.rawName.kotlinSpringBootStringLiteral)\(required)) \(propertyName): \(typeDeclaration)\(defaultDeclaration)"
            case .header:
                return
                    "@RequestHeader(\(parameter.rawName.kotlinSpringBootStringLiteral)\(required)) \(propertyName): \(typeDeclaration)\(defaultDeclaration)"
            case .cookie:
                return
                    "@CookieValue(\(parameter.rawName.kotlinSpringBootStringLiteral)\(required)) \(propertyName): \(typeDeclaration)\(defaultDeclaration)"
        }
    }

    private func requestProperties(_ operation: ApiOperation) -> [(
        property: KotlinSpringBootProperty, dataType: ApiTypeSchema?,
        parameterType: ApiParameter.DataType?,
    )] {
        var properties:
            [(
                property: KotlinSpringBootProperty, dataType: ApiTypeSchema?,
                parameterType: ApiParameter.DataType?,
            )] = operation.expandedParameters.map { parameter in
                let typeName = parameter.dataType.kotlinSpringBootTypeName(options: options)
                let defaultValue = parameterDefaultValue(parameter)
                return (
                    property: KotlinSpringBootProperty(
                        name: parameter.propertyName.kotlinSpringBootPropertyName,
                        typeName: typeName,
                        nullable: !parameter.isRequired && defaultValue == nil,
                        defaultValue: defaultValue,
                        annotations: [],
                    ),
                    dataType: nil as ApiTypeSchema?,
                    parameterType: parameter.dataType,
                )
            }

        switch operation.request {
            case let .json(type):
                if let type {
                    properties.append(
                        (
                            property: KotlinSpringBootProperty(
                                name: "body",
                                typeName: type.kotlinSpringBootTypeName(options: options),
                                nullable: false,
                                defaultValue: nil,
                                annotations: [],
                            ),
                            dataType: type,
                            parameterType: nil,
                        ),
                    )
                }
            case .binary,
                 .file:
                properties.append(
                    (
                        property: KotlinSpringBootProperty(
                            name: "body", typeName: .init("ByteArray"), nullable: false, defaultValue: nil,
                            annotations: [],
                        ),
                        dataType: nil,
                        parameterType: nil,
                    ),
                )
            case .multiPart:
                properties.append(
                    (
                        property: KotlinSpringBootProperty(
                            name: "body",
                            typeName: .init(
                                operation.repeatedMultipartParts.isEmpty
                                    ? "Map<String, GeneratedMultipartPart?>"
                                    : "Map<String, List<GeneratedMultipartPart>>",
                                imports: runtimeImports(["GeneratedMultipartPart"]),
                            ),
                            nullable: false,
                            defaultValue: nil,
                            annotations: [],
                        ),
                        dataType: nil,
                        parameterType: nil,
                    ),
                )
            case .none:
                break
        }
        if operation.response.eventStream?.resumable == true {
            properties.append(
                (
                    property: KotlinSpringBootProperty(
                        name: "lastEventId", typeName: .init("String"), nullable: true, defaultValue: nil,
                        annotations: [],
                    ),
                    dataType: nil,
                    parameterType: nil,
                ),
            )
        }
        return properties
    }

    private func parameterDefaultValue(_ parameter: ApiParameter) -> String? {
        if parameter.isGeneratedRequiredAuthorizationHeader {
            return nil
        }
        return parameter.dataType.kotlinSpringBootDefaultValue(options: options)
    }

    private func serviceRequestDeclaration(_ operation: ApiOperation) -> String {
        let expression = serviceRequestExpression(operation)
        if expression.contains("\n") {
            return """
                    val serviceRequest =
            \(expression.prepad(3))
            """
        }
        return "        val serviceRequest = \(expression)"
    }

    private func serviceRequestExpression(_ operation: ApiOperation) -> String {
        let requestName = operation.kotlinSpringBootRequestTypeName(
            moduleName: module.name, definitionName: definition.name,
        )
        let authorization = operation.expandedParameters.first(where: \.isGeneratedRequiredAuthorizationHeader)?
            .propertyName.kotlinSpringBootPropertyName
        let arguments = requestProperties(operation).map { item in
            let value = item.property.name == authorization
                ? "\(item.property.name) ?: throw ResponseStatusException(HttpStatus.BAD_REQUEST, \"Missing Authorization header\")"
                : serviceRequestValueExpression(item: item, operation: operation)
            return "\(item.property.name) =\(value.hasPrefix("\n") ? "" : " ")\(value)"
        }
        guard !arguments.isEmpty else {
            return "\(requestName)()"
        }
        return Block {
            "\(requestName)("
            Indentation {
                NodeList(arguments.map { "\($0)," as any Node })
            }
            ")"
        }
        .toString()
    }

    private func serviceRequestValueExpression(
        item: (
            property: KotlinSpringBootProperty, dataType: ApiTypeSchema?,
            parameterType: ApiParameter.DataType?,
        ),
        operation: ApiOperation,
    ) -> String {
        let propertyName = item.property.name
        if propertyName == "body", case let .json(type?) = operation.request {
            return "GeneratedJson.decodeBody(\(type.kotlinSpringBootBodySerializer(options: options).expression), body, servletRequest)"
        }
        guard propertyName == "body",
              case let .multiPart(parts) = operation.request else {
            return item.parameterType.map {
                serviceRequestParameterValueExpression(
                    propertyName: propertyName, dataType: $0, nullable: item.property.nullable,
                )
            } ?? propertyName
        }
        let entries = parts.map { part in
            let name = part.kotlinSpringBootStringLiteral
            let value = "\(part.kotlinSpringBootPropertyName)?.let(GeneratedMultipartPart::from)"
            guard !operation.repeatedMultipartParts.isEmpty else {
                return "\(name) to \(value)"
            }
            guard operation.repeatedMultipartParts.contains(part) else {
                return "\(name) to listOfNotNull(\(value))"
            }
            let maximum = operation.maxMultipartParts[part].map { ", maximum = \($0)" } ?? ""
            return "\(name) to GeneratedMultipartPart.fromAll(\(name), \(part.kotlinSpringBootPropertyName)\(maximum))"
        }
        guard !operation.repeatedMultipartParts.isEmpty else {
            return "mapOf(\(entries.joined(separator: ", ")))"
        }
        return "\n    mapOf(\n\(entries.map { "        \($0),\n" }.joined())    )"
    }

    private func serviceRequestParameterValueExpression(
        propertyName: String,
        dataType: ApiParameter.DataType,
        nullable: Bool,
    ) -> String {
        switch dataType {
            case let .stringEnumValue(type, _):
                let typeDeclaration = type.kotlinSpringBootTypeName(options: options).declaration
                return nullable
                    ? "\(propertyName)?.let { \(parseBadRequestExpression("\(typeDeclaration).fromValue(it)")) }"
                    : parseBadRequestExpression("\(typeDeclaration).fromValue(\(propertyName))")
            case let .intEnumValue(type, _):
                let typeDeclaration = type.kotlinSpringBootTypeName(options: options).declaration
                return nullable
                    ? "\(propertyName)?.let { \(parseBadRequestExpression("\(typeDeclaration).fromValue(it)")) }"
                    : parseBadRequestExpression("\(typeDeclaration).fromValue(\(propertyName))")
            case let .stringEnumArray(type, _):
                let typeDeclaration = type.kotlinSpringBootTypeName(options: options).declaration
                return nullable
                    ? "\(propertyName)?.map { \(parseBadRequestExpression("\(typeDeclaration).fromValue(it)")) }"
                    : "\(propertyName).map { \(parseBadRequestExpression("\(typeDeclaration).fromValue(it)")) }"
            case let .intEnumArray(type, _):
                let typeDeclaration = type.kotlinSpringBootTypeName(options: options).declaration
                return nullable
                    ? "\(propertyName)?.map { \(parseBadRequestExpression("\(typeDeclaration).fromValue(it)")) }"
                    : "\(propertyName).map { \(parseBadRequestExpression("\(typeDeclaration).fromValue(it)")) }"
            case .dateTime:
                return nullable
                    ? "\(propertyName)?.let { \(parseBadRequestExpression("Instant.parse(it)")) }"
                    : parseBadRequestExpression("Instant.parse(\(propertyName))")
            case .date:
                return nullable
                    ? "\(propertyName)?.let { \(parseBadRequestExpression("LocalDate.parse(it)")) }"
                    : parseBadRequestExpression("LocalDate.parse(\(propertyName))")
            case .time:
                return nullable
                    ? "\(propertyName)?.let { \(parseBadRequestExpression("LocalTime.parse(it)")) }"
                    : parseBadRequestExpression("LocalTime.parse(\(propertyName))")
            case .uint,
                 .uint32:
                return unsignedValueExpression("toUInt()", propertyName: propertyName, nullable: nullable)
            case .uint16:
                return unsignedValueExpression("toUShort()", propertyName: propertyName, nullable: nullable)
            case .uint64:
                return unsignedValueExpression("toULong()", propertyName: propertyName, nullable: nullable)
            case .uintArray,
                 .uint32Array:
                return unsignedArrayExpression("toUInt()", propertyName: propertyName, nullable: nullable)
            case .uint16Array:
                return unsignedArrayExpression("toUShort()", propertyName: propertyName, nullable: nullable)
            case .uint64Array:
                return unsignedArrayExpression("toULong()", propertyName: propertyName, nullable: nullable)
            default:
                return propertyName
        }
    }

    private func unsignedValueExpression(_ conversion: String, propertyName: String, nullable: Bool) -> String {
        nullable
            ? "\(propertyName)?.let { \(parseBadRequestExpression("it.\(conversion)")) }"
            : parseBadRequestExpression("\(propertyName).\(conversion)")
    }

    private func unsignedArrayExpression(_ conversion: String, propertyName: String, nullable: Bool) -> String {
        "\(propertyName)\(nullable ? "?" : "").map { \(parseBadRequestExpression("it.\(conversion)")) }"
    }

    private func parseBadRequestExpression(_ expression: String) -> String {
        "this.badRequestOnParse { \(expression) }"
    }

    private func parseBadRequestHelperDeclaration() -> String {
        guard needsParseBadRequestHelper else {
            return ""
        }
        return """
            private fun <T> badRequestOnParse(block: () -> T): T =
                try {
                    block()
                } catch (exception: Exception) {
                    throw ResponseStatusException(HttpStatus.BAD_REQUEST, exception.message, exception)
                }
        """
    }

    private var needsParseBadRequestHelper: Bool {
        routableOperations.contains { operation in
            operation.response.messageChannel == nil && operation.expandedParameters.contains { parameter in
                parameter.dataType.needsSpringBootParseBadRequestHelper
            }
        }
    }

    /// The operation id and policy that the interceptor and the controller hand to the security middleware.
    private func securityArguments(_ operation: ApiOperation) -> String? {
        let operationID = operationID(operation).kotlinSpringBootStringLiteral
        return switch operation.security {
            case .secured:
                operationID
            case .optional:
                "\(operationID), optional = true"
            case .unsecured:
                nil
        }
    }

    private func responseEncodeLine(_ operation: ApiOperation) -> String {
        let validStatusCodes = "setOf(\(validStatusCodes(operation).map(String.init).joined(separator: ", ")))"
        return switch operation.response {
            case .none:
                "GeneratedResponseEntityEncoder.empty(serviceResponse, validStatusCodes = \(validStatusCodes))"
            case let .binary(mimeType):
                "GeneratedResponseEntityEncoder.binary(serviceResponse, MediaType.parseMediaType(\(mimeType.kotlinSpringBootStringLiteral)), validStatusCodes = \(validStatusCodes))"
            case let .json(type):
                "GeneratedResponseEntityEncoder.json(serviceResponse, \(type?.kotlinSpringBootBodySerializer(options: options).expression ?? "serializer<Unit>()"), validStatusCodes = \(validStatusCodes))"
            case let .eventStream(stream):
                "eventStreams.\(stream.resumable ? "messages" : "events")(serviceResponse, validStatusCodes = \(validStatusCodes))"
            case .messageChannel:
                preconditionFailure("Message channels are served by a WebSocket handler, not a controller route")
        }
    }

    private func validStatusCodes(_ operation: ApiOperation) -> [Int] {
        operation.acceptableStatuses
    }

    private func responseType(_ operation: ApiOperation) -> String {
        switch operation.response {
            case .none:
                "GeneratedResponse<Unit>"
            case .binary:
                "GeneratedResponse<ByteArray>"
            case let .json(type):
                "GeneratedResponse<\(type.map { $0.kotlinSpringBootTypeName(options: options).declaration } ?? "Unit")>"
            case let .eventStream(stream):
                stream.resumable
                    ? "GeneratedResponse<Flow<StreamMessage<\(eventTypeName(operation))>>>"
                    : "GeneratedResponse<Flow<\(eventTypeName(operation))>>"
            case .messageChannel:
                preconditionFailure("Message channels are served by a WebSocket handler, not a controller route")
        }
    }

    private func controllerReturnType(_ operation: ApiOperation) -> String {
        switch operation.response {
            case .none:
                "ResponseEntity<Unit>"
            case .binary,
                 .json:
                "ResponseEntity<ByteArray>"
            case .eventStream:
                "ResponseEntity<SseEmitter>"
            case .messageChannel:
                preconditionFailure("Message channels are served by a WebSocket handler, not a controller route")
        }
    }

    private func consumesValue(_ request: ApiRequestBody) -> String? {
        switch request {
            case let .json(type):
                guard type != nil else {
                    return nil
                }
                return "MediaType.APPLICATION_JSON_VALUE"
            case let .binary(mimeType):
                return mediaTypeConstant(mimeType)
            case .file:
                return "MediaType.APPLICATION_OCTET_STREAM_VALUE"
            case .multiPart:
                return "MediaType.MULTIPART_FORM_DATA_VALUE"
            case .none:
                return nil
        }
    }

    private func producesValue(_ response: ApiResponseBody) -> String? {
        switch response {
            case .none:
                nil
            case .json:
                "MediaType.APPLICATION_JSON_VALUE"
            case let .binary(mimeType):
                mediaTypeConstant(mimeType)
            case .eventStream:
                "MediaType.TEXT_EVENT_STREAM_VALUE"
            case .messageChannel:
                preconditionFailure("Message channels are served by a WebSocket handler, not a controller route")
        }
    }

    private func mediaTypeConstant(_ mimeType: String) -> String {
        switch mimeType {
            case "application/octet-stream":
                "MediaType.APPLICATION_OCTET_STREAM_VALUE"
            case "application/json":
                "MediaType.APPLICATION_JSON_VALUE"
            case "text/plain":
                "MediaType.TEXT_PLAIN_VALUE"
            default:
                mimeType.kotlinSpringBootStringLiteral
        }
    }

    private func routePath(_ path: ApiOperationPath) -> String? {
        switch path {
            case let .relative(path):
                normalizedRelativePath(path)
            case .absolute,
                 .runtime:
                nil
        }
    }

    private func normalizedRelativePath(_ path: String) -> String {
        let routePath = path.split(whereSeparator: { $0 == "?" || $0 == "#" })
            .first
            .map(String.init) ?? ""
        return routePath.starts(with: "/") ? routePath : "/\(routePath)"
    }

    private func operationID(_ operation: ApiOperation) -> String {
        [module.name, definition.name, operation.name].filter { !$0.isEmpty }.joined(separator: ".")
    }

    private func requestImports(
        _: ApiOperation,
        properties: [(
            property: KotlinSpringBootProperty, dataType: ApiTypeSchema?,
            parameterType: ApiParameter.DataType?,
        )],
    ) -> [String] {
        var imports: Set<String> = []
        for item in properties {
            imports.formUnion(item.property.imports)
            imports.formUnion(importsProvider(item.dataType, packageName))
            if let parameterType = item.parameterType {
                imports.formUnion(parameterImportsProvider(parameterType, packageName))
                imports.formUnion(parameterType.kotlinSpringBootTypeName(options: options).imports)
            }
        }
        return Array(imports)
    }

    private func serviceImports() -> [String] {
        var imports: Set<String> = runtimeImports(["GeneratedResponse"])
        imports.formUnion([
            "org.springframework.context.annotation.Fallback",
            "org.springframework.http.HttpStatus",
            "org.springframework.stereotype.Service",
            "org.springframework.web.server.ResponseStatusException"
        ])
        for operation in routableOperations {
            imports.formUnion(importsProvider(operation.response.dataType, packageName))
            imports.formUnion(
                operation.response.dataType?.kotlinSpringBootTypeName(options: options).imports ?? [],
            )
            if operation.response.messageChannel != nil {
                imports.insert("kotlinx.coroutines.flow.Flow")
            }
            if let stream = operation.response.eventStream {
                imports.insert("kotlinx.coroutines.flow.Flow")
                if stream.resumable {
                    imports.formUnion(runtimeImports(["StreamMessage"]))
                }
            }
        }
        return Array(imports)
    }

    private var hasEventStreams: Bool {
        routableOperations.contains { $0.response.eventStream != nil }
    }

    private var hasMessageChannels: Bool {
        routableOperations.contains { $0.response.messageChannel != nil }
    }

    /// Whether the controller calls the security middleware, and so cannot be created without one.
    private var requiresSecurity: Bool {
        routableOperations.contains { $0.security != .unsecured }
    }

    private func controllerImports() -> [String] {
        var imports: Set<String> = runtimeImports(["GeneratedResponseEntityEncoder"])
        if requiresSecurity {
            imports.formUnion(runtimeImports(["GeneratedSecurityMiddleware", "authorize"]))
        }
        if routableOperations.contains(where: { $0.security != .unsecured && $0.response.messageChannel == nil }) {
            imports.formUnion(runtimeImports(["GeneratedSecuredOperation"]))
        }
        imports.formUnion([
            "jakarta.servlet.http.HttpServletRequest",
            "org.springframework.http.MediaType",
            "org.springframework.http.ResponseEntity",
            "org.springframework.web.bind.annotation.CookieValue",
            "org.springframework.web.bind.annotation.DeleteMapping",
            "org.springframework.web.bind.annotation.GetMapping",
            "org.springframework.web.bind.annotation.PatchMapping",
            "org.springframework.web.bind.annotation.PathVariable",
            "org.springframework.web.bind.annotation.PostMapping",
            "org.springframework.web.bind.annotation.PutMapping",
            "org.springframework.web.bind.annotation.RequestBody",
            "org.springframework.web.bind.annotation.RequestHeader",
            "org.springframework.web.bind.annotation.RequestParam",
            "org.springframework.web.bind.annotation.RequestPart",
            "org.springframework.web.bind.annotation.RestController"
        ])
        let requiresAuthorizationHeader = routableOperations.contains { operation in
            operation.response.messageChannel == nil
                && operation.expandedParameters.contains(where: \.isGeneratedRequiredAuthorizationHeader)
        }
        if needsParseBadRequestHelper || requiresAuthorizationHeader {
            imports.formUnion([
                "org.springframework.http.HttpStatus",
                "org.springframework.web.server.ResponseStatusException"
            ])
        }
        if hasEventStreams {
            imports.formUnion(runtimeImports(["GeneratedEventStreamEncoder"]))
            imports.insert("org.springframework.web.servlet.mvc.method.annotation.SseEmitter")
        }
        if hasMessageChannels {
            imports.formUnion(runtimeImports(["GeneratedHandshakeRequest", "GeneratedMessageChannels"]))
            imports.formUnion([
                "kotlinx.coroutines.flow.Flow",
                "org.springframework.web.socket.config.annotation.WebSocketConfigurer",
                "org.springframework.web.socket.config.annotation.WebSocketHandlerRegistry"
            ])
        }
        if routableOperations.contains(where: \.request.isSpringBootMultipart) {
            imports.formUnion(runtimeImports(["GeneratedMultipartPart"]))
            imports.insert("jakarta.servlet.http.Part")
        }
        for operation in routableOperations {
            if case let .json(type?) = operation.request {
                imports.formUnion(runtimeImports(["GeneratedJson"]))
                imports.formUnion(type.kotlinSpringBootBodySerializer(options: options).imports)
            }
            if case let .json(type) = operation.response {
                imports.formUnion(type?.kotlinSpringBootBodySerializer(options: options).imports ?? ["kotlinx.serialization.serializer"])
            }
            imports.formUnion(importsProvider(operation.request.dataType, packageName))
            imports.formUnion(importsProvider(operation.response.dataType, packageName))
            imports.formUnion(
                operation.request.dataType?.kotlinSpringBootTypeName(options: options).imports ?? [],
            )
            imports.formUnion(
                operation.response.dataType?.kotlinSpringBootTypeName(options: options).imports ?? [],
            )
            for parameter in operation.expandedParameters {
                imports.formUnion(parameterImportsProvider(parameter.dataType, packageName))
                imports.formUnion(
                    parameter.dataType.kotlinSpringBootBindingTypeName(options: options).imports,
                )
                imports.formUnion(parameter.dataType.kotlinSpringBootTypeName(options: options).imports)
            }
        }
        return Array(imports)
    }

    private func runtimeImports(_ names: [String]) -> Set<String> {
        guard packageName != options.basePackage else {
            return []
        }
        return Set(names.map { "\(options.basePackage).\($0)" })
    }
}

private extension ApiRequestBody {
    var isSpringBootMultipart: Bool {
        switch self {
            case .multiPart:
                true
            default:
                false
        }
    }
}

private extension Int {
    var isHttpBodylessStatus: Bool {
        (100 ..< 200).contains(self) || self == 204 || self == 205 || self == 304
    }
}

private extension ApiParameter {
    var isGeneratedRequiredAuthorizationHeader: Bool {
        guard propertyName == "apiKey",
              location == .header,
              rawName.caseInsensitiveCompare("Authorization") == .orderedSame,
              isRequired else {
            return false
        }
        if case .string("") = dataType {
            return true
        }
        return false
    }
}

private extension ApiParameter.DataType {
    var needsSpringBootParseBadRequestHelper: Bool {
        switch self {
            case .stringEnumValue,
                 .stringEnumArray,
                 .intEnumValue,
                 .intEnumArray,
                 .dateTime,
                 .date,
                 .time,
                 .uint,
                 .uintArray,
                 .uint16,
                 .uint16Array,
                 .uint32,
                 .uint32Array,
                 .uint64,
                 .uint64Array:
                true
            default:
                false
        }
    }
}

private extension String {
    func kotlinSpringBootAppendingCommaToLastLine() -> String {
        var lines = components(separatedBy: "\n")
        guard let last = lines.indices.last else {
            return self
        }
        lines[last] += ","
        return lines.joined(separator: "\n")
    }
}
