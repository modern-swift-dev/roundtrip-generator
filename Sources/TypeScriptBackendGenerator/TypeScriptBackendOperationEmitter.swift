import Foundation
import GeneratorBuilder
import GeneratorModels

struct TypeScriptBackendOperationEmitter {
    enum RequestPolicy: String {
        case secured
        case optional
        case unsecured
    }

    let module: ApiModule
    let definition: ApiService
    let operation: ApiOperation
    let models: TypeScriptBackendModelEmitter
    let schemas: TypeScriptBackendSchemaCache

    var operationTypeName: String {
        "\(module.name.backendTypeName)\(definition.name.backendTypeName)\(operation.name.backendTypeName)"
    }

    var handlerName: String {
        operationTypeName.backendPropertyName
    }

    var operationIdentifier: String {
        "\(module.name.backendTypeName).\(definition.name.backendTypeName).\(operation.name.backendTypeName)"
    }

    var requestPolicy: RequestPolicy {
        switch operation.security {
            case .secured: .secured
            case .optional: .optional
            case .unsecured: .unsecured
        }
    }

    func handlerDeclaration() -> String {
        if messageChannel != nil {
            return messageChannelHandlerDeclaration()
        }
        let requestType = handlerRequestType()
        let responseType = handlerResponseType()
        let inputDeclaration = parameterInputDeclaration()
        // Output schema bindings do not apply to event streams: each event's data has its own binding.
        let (streamParameter, outputBinding) = eventStream == nil
            ? ("", "Bindings[\"\(handlerName)\"]")
            : (", signal: AbortSignal", "{}")
        return """
        \(inputDeclaration)
        \(eventStreamDeclarations())
        export type \(operationTypeName)Handler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}\(isMultipart ? ", Multipart extends GeneratedMultipartAdapters = {}" : "")> = (input: GeneratedHandlerInput<Bindings[\"\(handlerName)\"], \(requestType)>, context: GeneratedHandlerContext<Integration, "\(requestPolicy.rawValue)">\(streamParameter)) => GeneratedHandlerOutput<\(outputBinding), \(responseType)>;
        """
    }

    var eventStream: ApiEventStream? {
        operation.response.eventStream
    }

    private var eventTypeName: String {
        "\(operationTypeName)Event"
    }

    private var eventEncoderName: String {
        "encodeEvent_\(handlerName)"
    }

    private var streamMessageEncoderName: String {
        "encodeStreamMessage_\(handlerName)"
    }

    private var eventBinderName: String {
        "bindEvent_\(handlerName)"
    }

    /// The event union as the handler yields it, with each event's data typed by its schema binding, if any.
    private var boundEventTypeName: String {
        "\(eventTypeName)<Bindings[\"\(handlerName)\"]>"
    }

    /// The event union, its Zod codec, and the encoders that validate each event and turn it into an SSE frame.
    private func eventStreamDeclarations() -> String {
        guard let eventStream else {
            return ""
        }
        let members = eventStream.events.map { event in
            let type = event.propertyName.backendPropertyName.backendStringLiteral
            return if let dataType = event.dataType {
                "    | { type: \(type); data: GeneratedEventDataValue<Binding, \(type), \(models.typeDeclaration(for: dataType))> }"
            } else {
                "    | { type: \(type) }"
            }
        }
        let wireSchemaName = "\(eventTypeName)WireSchema"
        let schemaMembers = eventStream.events.map { event in
            let type = event.propertyName.backendPropertyName.backendStringLiteral
            let fields = ["type: z.literal(\(type)),"] + (event.dataType.map { ["data: \(models.schemaExpression(for: $0)),"] } ?? [])
            return "z.object({\n\(fields.joined(separator: "\n").prepad())\n})"
        }
        let codecCases = eventStream.events.map { event in
            let type = event.propertyName.backendPropertyName.backendStringLiteral
            let data = event.dataType.map {
                ", data: \(models.encodeExpression(for: $0, value: "value.data", validation: .enclosingSchema, schemas: schemas))"
            } ?? ""
            return """
            case \(type):
                return \(wireSchemaName)().parse({ type: value.type\(data) });
            """
        }
        let frameCases = eventStream.events.map { event in
            let type = event.propertyName.backendPropertyName.backendStringLiteral
            let wireName = event.rawName.backendStringLiteral
            return event.dataType == nil
                ? "case \(type): return { event: \(wireName) };"
                : "case \(type): return { event: \(wireName), data: stringifyJsonResponse(wire.data) };"
        }
        let messageEncoder = eventStream.resumable
            ? """

            function \(streamMessageEncoderName)<Event>(message: StreamMessage<Event>, bind: (event: Event) => \(eventTypeName)): GeneratedEventFrame {
                if (typeof message !== "object" || message === null) {
                    throw new Error("Invalid stream message");
                }
                return { ...\(eventEncoderName)(bind(message.event)), id: message.id };
            }
            """
            : ""
        return """
        export type \(eventTypeName)<\(eventStream.events.contains { $0.dataType != nil } ? "" : "_")Binding = {}> =
        \(members.joined(separator: "\n"));

        export const \(wireSchemaName) = lazySchema(() => z.discriminatedUnion("type", [
        \(schemaMembers.joined(separator: ",\n").prepad())
        ]));

        export function encode\(eventTypeName)(value: \(eventTypeName)): z.output<ReturnType<typeof \(wireSchemaName)>> {
            switch (value.type) {
        \(codecCases.joined(separator: "\n").prepad(2))
                default:
                    return \(wireSchemaName)().parse(value);
            }
        }

        function \(eventEncoderName)(event: \(eventTypeName)): GeneratedEventFrame {
            const wire = encode\(eventTypeName)(event);
            switch (wire.type) {
        \(frameCases.joined(separator: "\n").prepad(2))
            }
        }\(messageEncoder)
        """
    }

    /// Applies each event's schema binding, which turns the handler's application value into the generated event data.
    private func eventBinderSource() -> String {
        guard let eventStream else {
            return ""
        }
        let dataEvents = eventStream.events.filter { $0.dataType != nil }
        guard !dataEvents.isEmpty else {
            return "const \(eventBinderName) = (event: \(boundEventTypeName)): \(eventTypeName) => event as \(eventTypeName);"
        }
        let cases = dataEvents.map { event in
            let type = event.propertyName.backendPropertyName.backendStringLiteral
            return """
            case \(type): {
                const binding = bindings?.\(handlerName)?.events?.[\(type)];
                return (binding ? { type: event.type, data: binding.parse(event.data) } : event) as \(eventTypeName);
            }
            """
        }
        return """
        const \(eventBinderName) = (event: \(boundEventTypeName)): \(eventTypeName) => {
            switch (event.type) {
        \(cases.joined(separator: "\n").prepad(2))
                default:
                    return event as \(eventTypeName);
            }
        };
        """
    }

    /// The type of this operation's entry in `GeneratedSchemaBindings`.
    func schemaBindingType() -> String {
        if messageChannel != nil {
            return "GeneratedMessageChannelBinding"
        }
        if let eventStream {
            let data = eventStream.events.compactMap { event in
                event.dataType.map { "\(event.propertyName.backendPropertyName): \(models.typeDeclaration(for: $0))" }
            }
            return "GeneratedEventStreamBinding<{\(data.isEmpty ? "" : " \(data.joined(separator: "; ")) ")}>"
        }
        let responseTypes = successBodyTypes
        return "GeneratedOperationBinding<unknown, unknown, \(responseTypes.isEmpty ? "unknown" : responseTypes.joined(separator: " | "))>"
    }

    /// The types of the JSON bodies of the successful statuses. One output schema binding handles all of them.
    private var successBodyTypes: [String] {
        ([operation.response] + operation.successResponses.map(\.response)).compactMap { response in
            if case let .json(dataType?) = response {
                models.typeDeclaration(for: dataType)
            } else {
                nil
            }
        }
        .uniqued()
    }

    func handlerField() -> String {
        "\(handlerName)?: \(operationTypeName)Handler<Bindings, Integration\(isMultipart ? ", Multipart" : "")>;"
    }

    var isMultipart: Bool {
        if case .multiPart = operation.request {
            return true
        }
        return false
    }

    var multipartAdapterVariable: String {
        "multipartAdapter_\(handlerName)"
    }

    /// The declared limits of repeated parts, as an object literal by part name.
    private var maxMultipartParts: String {
        let limits = operation.maxMultipartParts.sorted { $0.key < $1.key }.map { "\($0.key.backendStringLiteral): \($0.value)" }
        return limits.isEmpty ? "{}" : "{ \(limits.joined(separator: ", ")) }"
    }

    private func multipartAdapterCreationSource() -> String {
        guard case let .multiPart(parts) = operation.request else {
            return ""
        }
        let requiredParts = parts.filter { !operation.optionalMultipartParts.contains($0) }.map(\.backendStringLiteral).joined(separator: ", ")
        return """
        const \(multipartAdapterVariable)Factory = options?.multipart?.\(handlerName);
        if (\(handlerVariable) && !\(multipartAdapterVariable)Factory) { throw new Error(\("Missing multipart adapter for \(handlerName)".backendStringLiteral)); }
        const \(multipartAdapterVariable) = \(handlerVariable) && \(multipartAdapterVariable)Factory?.({
            id: \(operationIdentifier.backendStringLiteral),
            requiredParts: [\(requiredParts)],
            maxParts: \(maxMultipartParts),
            maxBodySize: bodyLimits.upload
        }) as GeneratedMultipartAdapter<GeneratedMultipartAdapterPart<Multipart["\(handlerName)"]>> | undefined;
        """
    }

    var requiresInputSchemaBinding: Bool {
        ([operation.request.dataType] + operation.backendParameters.map(\.dataType.backendDataType))
            .contains { $0?.containsBackendCustomizableType == true }
    }

    var requiresOutputSchemaBinding: Bool {
        operation.response.dataType?.containsBackendCustomizableType == true
            || operation.successResponses.contains { $0.response.dataType?.containsBackendCustomizableType == true }
    }

    func schemaBindingValidation() -> String {
        var lines: [String] = []
        if requiresInputSchemaBinding {
            lines.append("if (!bindings?.\(handlerName)?.input) { throw new Error(\"Missing schema binding for \(handlerName) input\"); }")
        }
        if requiresOutputSchemaBinding {
            lines.append("if (!bindings?.\(handlerName)?.output) { throw new Error(\"Missing schema binding for \(handlerName) output\"); }")
        }
        if let eventStream {
            lines.append("if (bindings?.\(handlerName)?.output) { throw new Error(\"Event stream operation \(handlerName) does not support an output schema binding\"); }")
            for event in eventStream.events where event.dataType?.containsBackendCustomizableType == true {
                let type = event.propertyName.backendPropertyName
                lines.append("if (!bindings?.\(handlerName)?.events?.[\(type.backendStringLiteral)]) { throw new Error(\"Missing schema binding for \(handlerName) event \(type)\"); }")
            }
        }
        if messageChannel != nil {
            lines.append("if (bindings?.\(handlerName)?.output) { throw new Error(\"Message channel operation \(handlerName) does not support an output schema binding\"); }")
        }
        return lines.joined(separator: "\n")
    }

    private var handlerVariable: String {
        "handler_\(handlerName)"
    }

    /// Checks that the application provides everything the operation's route needs. It installs nothing.
    func registrationCheckSource() -> String {
        let policyValidation = requestPolicy == .unsecured
            ? ""
            : "if (!options?.integration?.\(requestPolicy.rawValue)) { throw new Error(\("Missing \(requestPolicy.rawValue) request policy".backendStringLiteral)); }"
        let checks = [schemaBindingValidation(), policyValidation]
            .filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
            .joined(separator: "\n")
        return [
            "const \(handlerVariable) = handlers.\(handlerName);",
            checks.isEmpty ? "" : "if (\(handlerVariable)) {\n\(checks.prepad(4))\n}",
            multipartAdapterCreationSource()
        ]
        .filter { !$0.isEmpty }
        .joined(separator: "\n")
    }

    /// Installs the route of an operation that has a handler.
    func registrationSource() -> String {
        """
        if (\(handlerVariable)\(isMultipart ? " && \(multipartAdapterVariable)" : "")) {
        \(publicErrorSerializerSource().prepad(4))
        \(eventBinderSource().prepad(4))
        \(routeSource().prepad(4))
        }
        """
    }

    private func routeSource() -> String {
        if messageChannel != nil {
            return messageChannelRouteSource()
        }
        let method = operation.method.rawValue
        let status = operation.acceptableStatuses.first ?? 200
        let routeMiddleware = [
            "...(options?.integration?.\(requestPolicy.rawValue)?.middleware ?? [])",
            "...(options?.operationMiddleware?.\(handlerName) ?? [])",
            "generatedRequestContextMiddleware(options?.integration?.\(requestPolicy.rawValue))",
            isMultipart ? "generatedUploadLimit(bodyLimits.upload), ...\(multipartAdapterVariable).middleware" : nil,
            requestParser()
        ]
        .compactMap(\.self)
        .joined(separator: ", ")
        return """
            router.\(method)(\(routePattern.backendStringLiteral), ...generatedGuardedMiddleware([\(routeMiddleware)]), async (request: Request, response: Response, next: NextFunction) => {
            \(applicationRequestPreparation().prepad(4))
        \(inputDecodingSource())

            \(eventStreamCancellationSource().prepad(4))
                try {
                    const handlerOutput = await \(handlerVariable)(input, generatedRequestContext<GeneratedHandlerContext<Integration, "\(requestPolicy.rawValue)">>(request)\(eventStream == nil ? "" : ", eventStreamController.signal"));
                    try {
                        const output = normalizeGeneratedResponse(handlerOutput, \(status));
                        validateGeneratedResponseStatus(output.status, [\(responseStatuses.map(String.init).joined(separator: ", "))]);
            \(responseHandling().prepad(8))
                    } catch (error) {
                        next(new GeneratedValidationError(\(operationIdentifier.backendStringLiteral), "output", error));
                    }
                } catch (error) {
                    next(generatedThrownError(error));
                }
            }, \(errorMiddlewareSource()));
        """
    }

    /// Decodes the request into the handler's `input`, or passes an input validation error to `next`.
    /// Its lines are indented for the body of a route handler.
    private func inputDecodingSource() -> String {
        """
                let decodedInput: \(handlerRequestType());
                try {
            \(requestDecodeLines().prepad(4))
                } catch (error) {
                    next(new GeneratedValidationError(\(operationIdentifier.backendStringLiteral), "input", error));
                    return;
                }

                let input: GeneratedHandlerInput<Bindings["\(handlerName)"], \(handlerRequestType())>;
                try {
                    input = (bindings?.\(handlerName)?.input ? bindings.\(handlerName).input.parse(decodedInput) : decodedInput) as GeneratedHandlerInput<Bindings["\(handlerName)"], \(handlerRequestType())>;
                } catch (error) {
                    next(error instanceof z.ZodError ? new GeneratedValidationError(\(operationIdentifier.backendStringLiteral), "input", error) : generatedThrownError(error));
                    return;
                }
        """
    }

    /// Creates the handler's signal, which the runtime aborts when the client disconnects before the stream ends.
    /// The handler is not called for a client that already left.
    private func eventStreamCancellationSource() -> String {
        guard eventStream != nil else {
            return ""
        }
        return """
        const eventStreamController = createGeneratedEventStreamAbortController(response);
        if (eventStreamController.signal.aborted) {
            return;
        }
        """
    }

    private func publicErrorSerializerSource() -> String {
        let cases = operation.publicErrors.map { error in
            """
            if (output.status === \(error.status)) {
            \(responseHandling(for: error.response, usesOutputBinding: false).replacingOccurrences(of: "return;", with: "return true;").prepad(4))
                return true;
            }
            """
        }.joined(separator: "\n")
        let unused = cases.isEmpty ? "_" : ""
        return """
        const sendPublicError_\(handlerName) = (\(unused)output: GeneratedResponse<unknown>, \(unused)response: Response): boolean => {
        \(cases.prepad(4))
            return false;
        };
        """
    }

    private func errorMiddlewareSource() -> String {
        let bodyless = operation.publicErrors.filter {
            if case .none = $0.response {
                true
            } else {
                false
            }
        }.map(\.status)
        let bodylessCondition = bodyless.isEmpty ? "false" : "[\(bodyless.map(String.init).joined(separator: ", "))].includes(mapped.status)"
        return """
        async (error: unknown, _request: Request, response: Response, next: NextFunction) => {
            if (response.headersSent || response.writableEnded) {
                next(error);
                return;
            }
            if (error instanceof GeneratedValidationError && error.phase === "output") {
                next(error);
                return;
            }
            if (!options?.mapError) {
                next(error);
                return;
            }
            try {
                const mapped = await options.mapError(error);
                if (!mapped) {
                    if (isGeneratedBodyTooLarge(error)) {
                        next(error);
                        return;
                    }
                    throw new Error("Unmapped operation error");
                }
                const output = generatedResponse(\(bodylessCondition) ? undefined : mapped.value, { status: mapped.status, headers: { ...mapped.headers } });
                if (!sendPublicError_\(handlerName)(output, response)) {
                    throw new Error("Undeclared public error status");
                }
            } catch (failure) {
                next(new GeneratedValidationError(\(operationIdentifier.backendStringLiteral), "output", failure));
            }
        }
        """
    }

    private func applicationRequestPreparation() -> String {
        guard isMultipart else {
            return ""
        }
        return """
        let multipartParts: ReadonlyMap<string, readonly GeneratedMultipartAdapterPart<Multipart["\(handlerName)"]>[]>;
        try {
            multipartParts = await \(multipartAdapterVariable).read(request, response);
        } catch (error) {
            next(generatedThrownError(error));
            return;
        }
        if (response.headersSent || response.writableEnded) {
            return;
        }
        """
    }

    private func handlerRequestType() -> String {
        if !operation.backendParameters.isEmpty {
            return "\(operationTypeName)Input\(isMultipart ? "<Multipart>" : "")"
        }
        return switch operation.request {
            case .none:
                "void"
            case .binary,
                 .file:
                "Uint8Array"
            case let .json(dataType):
                dataType.map { models.typeDeclaration(for: $0) } ?? "void"
            case .multiPart:
                multipartBodyType()
        }
    }

    private func handlerResponseType() -> String {
        ([operation.response] + operation.successResponses.map(\.response) + operation.publicErrors.map(\.response))
            .map(handlerResponseType(for:))
            .uniqued()
            .joined(separator: " | ")
    }

    private func handlerResponseType(for response: ApiResponseBody) -> String {
        switch response {
            case .none:
                "void"
            case .binary:
                "Uint8Array"
            case let .json(dataType):
                dataType.map { models.typeDeclaration(for: $0) } ?? "void"
            case let .eventStream(stream):
                stream.resumable ? "AsyncIterable<StreamMessage<\(boundEventTypeName)>>" : "AsyncIterable<\(boundEventTypeName)>"
            case .messageChannel:
                "AsyncIterable<\(serverMessageTypeName)>"
        }
    }

    private func requestParser() -> String? {
        switch operation.request {
            case .none:
                nil
            case .json:
                "options?.jsonBodyParser ?? express.raw({ type: \"application/json\", limit: bodyLimits.json })"
            case let .binary(mimeType):
                "options?.rawBodyParser ?? express.raw({ type: \(mimeType.backendStringLiteral), limit: bodyLimits.upload })"
            case .file:
                "options?.rawBodyParser ?? express.raw({ type: () => true, limit: bodyLimits.upload })"
            case .multiPart:
                nil
        }
    }

    private func requestDecodeLines() -> String {
        if !operation.backendParameters.isEmpty {
            return parameterizedRequestDecodeLines()
        }
        switch operation.request {
            case .none:
                return "decodedInput = undefined;"
            case let .json(dataType):
                guard let dataType else {
                    return "decodedInput = undefined;"
                }
                let requestDecoder = models.decodeExpression(for: dataType, value: "parseJsonBody(request.body)", schemas: schemas)
                return """
                decodedInput = \(requestDecoder);
                """
            case .binary,
                 .file:
                return """
                if (!(request.body instanceof Uint8Array)) {
                    throw new Error("Invalid raw request body");
                }
                decodedInput = request.body;
                """
            case .multiPart:
                return "decodedInput = \(multipartBodyExpression());"
        }
    }

    private func responseHandling() -> String {
        let publicErrorHandling = "if (sendPublicError_\(handlerName)(output, response)) { return; }"
        let successHandling = operation.successResponses.map { success in
            """
            if (output.status === \(success.status)) {
            \(responseHandling(for: success.response, usesOutputBinding: true, requiredHeaders: success.requiredHeaders).prepad(4))
                return;
            }
            """
        }.joined(separator: "\n")
        return [publicErrorHandling, successHandling, responseHandling(for: operation.response, usesOutputBinding: true)]
            .filter { !$0.isEmpty }
            .joined(separator: "\n")
    }

    private func responseHandling(for response: ApiResponseBody, usesOutputBinding: Bool, requiredHeaders: [String] = []) -> String {
        let requiredHeadersValidation = requiredHeaders.map { name in
            """
            if (!Object.entries(output.headers).some(([headerName, value]) => headerName.toLowerCase() === \(name.lowercased().backendStringLiteral) && typeof value === "string" && value.length > 0)) {
                throw new Error(\("Missing required response header: \(name)".backendStringLiteral));
            }
            """
        }.joined(separator: "\n")
        switch response {
            case .none:
                return """
                if (output.value !== undefined) {
                    throw new Error("Bodyless response cannot include a response value");
                }
                \(requiredHeadersValidation)
                \(responseHeadersSource())
                response.status(output.status).end();
                """
            case let .binary(mimeType):
                return """
                if (!(output.value instanceof Uint8Array)) {
                    throw new Error("Invalid raw response body");
                }
                \(requiredHeadersValidation)
                \(responseHeadersSource())
                if (!generatedResponseHasBody(output.status)) {
                    response.status(output.status).end();
                    return;
                }
                const contentType = output.headers["Content-Type"] ?? output.headers["content-type"] ?? \(mimeType.backendStringLiteral);
                response.status(output.status).type(contentType).send(output.value);
                """
            case let .json(dataType):
                guard let dataType else {
                    return "\(requiredHeadersValidation)\n\(responseHeadersSource())\nresponse.status(output.status).end();"
                }
                let responseEncoder = models.encodeRootExpression(for: dataType, value: usesOutputBinding ? "publicOutput" : "publicErrorOutput", schemas: schemas)
                if !usesOutputBinding {
                    let responseType = models.typeDeclaration(for: dataType)
                    return """
                    const publicErrorOutput = output.value as \(responseType);
                    const body = \(responseEncoder);
                    const responseBody = stringifyJsonResponse(body);
                    \(requiredHeadersValidation)
                    \(responseHeadersSource())
                    response.status(output.status).type("application/json").send(responseBody);
                    """
                }
                let responseType = models.typeDeclaration(for: dataType)
                // A binding's output can be the body of any successful status, so only the status tells several types apart.
                let outputType = successBodyTypes.count == 1 ? "GeneratedWireOutput<Bindings[\"\(handlerName)\"], \(responseType)>" : responseType
                return """
                let publicOutput: \(outputType);
                try {
                    publicOutput = (bindings?.\(handlerName)?.output ? bindings.\(handlerName).output.parse(output.value) : output.value) as \(outputType);
                } catch (error) {
                    next(error instanceof z.ZodError ? new GeneratedValidationError(\(operationIdentifier.backendStringLiteral), "output", error) : generatedThrownError(error));
                    return;
                }
                const body = \(responseEncoder);
                const responseBody = stringifyJsonResponse(body);
                \(requiredHeadersValidation)
                \(responseHeadersSource())
                if (!generatedResponseHasBody(output.status)) {
                    response.status(output.status).end();
                    return;
                }
                response.status(output.status).type("application/json").send(responseBody);
                """
            case let .eventStream(stream):
                let encoder = stream.resumable
                    ? "(message: StreamMessage<\(boundEventTypeName)>) => \(streamMessageEncoderName)(message, \(eventBinderName))"
                    : "(event: \(boundEventTypeName)) => \(eventEncoderName)(\(eventBinderName)(event))"
                return "await sendGeneratedEventStream(response, output, eventStreamController, eventStreamKeepAliveIntervalMs, \(encoder));"
            case .messageChannel:
                preconditionFailure("Message channel routes complete an upgrade instead of writing a response")
        }
    }

    private func responseHeadersSource() -> String {
        "setGeneratedResponseHeaders(response, output.headers);"
    }

    private var responseStatuses: [Int] {
        operation.acceptableStatuses + operation.publicErrors.map(\.status)
    }

    private func parameterInputDeclaration() -> String {
        guard !operation.backendParameters.isEmpty else {
            return ""
        }
        var properties = operation.backendParameters.map { parameter in
            let optional = parameter.isRequired ? "" : "?"
            let undefined = parameter.isRequired ? "" : " | undefined"
            return "    \(parameter.propertyName.backendPropertyName)\(optional): \(parameterTypeDeclaration(for: parameter.dataType))\(undefined);"
        }
        if hasRequestBody {
            properties.append("    body: \(handlerBodyType());")
        }
        return """
        export interface \(operationTypeName)Input\(isMultipart ? "<Multipart extends GeneratedMultipartAdapters = {}>" : "") {
        \(properties.joined(separator: "\n"))
        }
        """
    }

    private func parameterizedRequestDecodeLines() -> String {
        let parameterLines = operation.backendParameters.map(parameterDecodeLines).joined(separator: "\n")
        let bodyLines: String = switch operation.request {
            case let .json(dataType):
                dataType.map {
                    "const body = \(models.decodeExpression(for: $0, value: "parseJsonBody(request.body)", schemas: schemas));"
                } ?? "const body = undefined;"
            case .binary,
                 .file:
                """
                if (!(request.body instanceof Uint8Array)) {
                    throw new Error("Invalid raw request body");
                }
                const body = request.body;
                """
            case .multiPart:
                "const body = \(multipartBodyExpression());"
            case .none:
                ""
        }
        var fields = operation.backendParameters.map { parameter in
            "\(parameter.propertyName.backendPropertyName): parsed_\(parameterVariableName(parameter)),"
        }
        if hasRequestBody {
            fields.append("body,")
        }
        let decodedInput = "decodedInput = {\n\(fields.joined(separator: "\n").prepad())\n} as \(handlerRequestType());"
        return """
        \(parameterLines)
        \(bodyLines)
        \(decodedInput)
        """
    }

    private func parameterDecodeLines(_ parameter: ApiParameter) -> String {
        let variable = parameterVariableName(parameter)
        let raw = "raw_\(variable)"
        let parsed = parameterValueExpression(parameter, value: raw, required: parameter.isRequired)
        return """
        const \(raw) = readRequestParameter(request, \(parameter.location.rawValue.backendStringLiteral), \(parameter.rawName.backendStringLiteral));
        const parsed_\(variable) = \(parsed);
        """
    }

    private func parameterValueExpression(_ parameter: ApiParameter, value: String, required: Bool) -> String {
        parameterValueExpression(dataType: parameter.dataType, name: parameter.rawName, value: value, required: required)
    }

    private func parameterValueExpression(
        dataType: ApiParameter.DataType,
        name: String,
        value: String,
        required: Bool,
    ) -> String {
        let requiredLiteral = required ? "true" : "false"
        switch dataType {
            case .bool:
                return "parseParameterBoolean(\(value), \(name.backendStringLiteral), \(requiredLiteral))"
            case .string:
                return "parseParameterString(\(value), \(name.backendStringLiteral), \(requiredLiteral))"
            case .int,
                 .int64,
                 .uint,
                 .uint64:
                return "parseParameterBigInt(\(value), \(name.backendStringLiteral), \(requiredLiteral), \(bigIntLiteral(for: dataType, minimum: true)), \(bigIntLiteral(for: dataType, minimum: false)))"
            case .int16,
                 .int32,
                 .uint16,
                 .uint32:
                let bounds = narrowBounds(for: dataType)
                return "parseParameterNarrowInteger(\(value), \(name.backendStringLiteral), \(requiredLiteral), \(bounds.minimum), \(bounds.maximum))"
            case .dateTime:
                return "parseParameterDateTime(\(value), \(name.backendStringLiteral), \(requiredLiteral))"
            case .date:
                return "parseParameterDate(\(value), \(name.backendStringLiteral), \(requiredLiteral))"
            case .time:
                return "parseParameterTime(\(value), \(name.backendStringLiteral), \(requiredLiteral))"
            case .boolArray,
                 .stringArray,
                 .intArray,
                 .int16Array,
                 .int32Array,
                 .int64Array,
                 .uintArray,
                 .uint16Array,
                 .uint32Array,
                 .uint64Array:
                let item = parameterValueExpression(dataType: dataType.arrayItemDataType, name: name, value: "item", required: true)
                return "parseParameterArray(\(value), \(name.backendStringLiteral), \(requiredLiteral))?.map((item) => \(item))"
            case let .stringEnumValue(type, _):
                let parsed = "parseParameterText(\(value), \(name.backendStringLiteral), \(requiredLiteral))"
                return required
                    ? models.decodeExpression(for: type, value: parsed, schemas: schemas)
                    : "(() => { const value = \(parsed); return value === undefined ? undefined : \(models.decodeExpression(for: type, value: "value", schemas: schemas)); })()"
            case let .stringEnumArray(type, _):
                return "parseParameterArray(\(value), \(name.backendStringLiteral), \(requiredLiteral))?.map((item) => \(models.decodeExpression(for: type, value: "item", schemas: schemas)))"
            case let .intEnumValue(type, _):
                let parsed = "parseParameterBigInt(\(value), \(name.backendStringLiteral), \(requiredLiteral))"
                return required
                    ? models.decodeExpression(for: type, value: parsed, schemas: schemas)
                    : "(() => { const value = \(parsed); return value === undefined ? undefined : \(models.decodeExpression(for: type, value: "value", schemas: schemas)); })()"
            case let .intEnumArray(type, _):
                let item = models.decodeExpression(for: type, value: "parseParameterBigInt(item, \(name.backendStringLiteral), true)", schemas: schemas)
                return "parseParameterArray(\(value), \(name.backendStringLiteral), \(requiredLiteral))?.map((item) => \(item))"
        }
    }

    private func parameterTypeDeclaration(for dataType: ApiParameter.DataType) -> String {
        switch dataType {
            case .bool: "boolean"
            case .boolArray: "boolean[]"
            case .string,
                 .date,
                 .time: "string"
            case .stringArray: "string[]"
            case .dateTime: "Date"
            case .int,
                 .int64,
                 .uint,
                 .uint64: "bigint"
            case .int16,
                 .int32,
                 .uint16,
                 .uint32: "number"
            case .intArray,
                 .int64Array,
                 .uintArray,
                 .uint64Array: "bigint[]"
            case .int16Array,
                 .int32Array,
                 .uint16Array,
                 .uint32Array: "number[]"
            case let .stringEnumValue(type, _),
                 let .intEnumValue(type, _): models.typeDeclaration(for: type)
            case let .stringEnumArray(type, _),
                 let .intEnumArray(type, _): "\(models.typeDeclaration(for: type))[]"
        }
    }

    private func handlerBodyType() -> String {
        switch operation.request {
            case .none: "never"
            case .binary,
                 .file: "Uint8Array"
            case let .json(dataType): dataType.map { models.typeDeclaration(for: $0) } ?? "never"
            case .multiPart: multipartBodyType()
        }
    }

    private func multipartBodyType() -> String {
        guard case let .multiPart(parts) = operation.request else {
            return "never"
        }
        let requiredParts = parts.filter { !operation.optionalMultipartParts.contains($0) }.map(\.backendStringLiteral).joined(separator: " | ")
        return "GeneratedMultipartBody<GeneratedMultipartAdapterPart<Multipart[\"\(handlerName)\"]>, \(requiredParts.isEmpty ? "never" : requiredParts)>"
    }

    private func multipartBodyExpression() -> String {
        guard case let .multiPart(parts) = operation.request else {
            return "undefined"
        }
        let required = parts.filter { !operation.optionalMultipartParts.contains($0) }.map { part in
            "\(part.backendStringLiteral): generatedRequiredMultipartPart(multipartParts, \(part.backendStringLiteral))"
        }
        .joined(separator: ",\n")
        return """
        {
            parts: \(operation.maxMultipartParts.isEmpty ? "multipartParts" : "generatedLimitedMultipartParts(multipartParts, \(maxMultipartParts))"),
            required: {
        \(required.prepad(8))
            }
        } as \(multipartBodyType())
        """
    }

    private var hasRequestBody: Bool {
        switch operation.request {
            case .none: false
            case .json,
                 .binary,
                 .file,
                 .multiPart: true
        }
    }

    private func parameterVariableName(_ parameter: ApiParameter) -> String {
        parameter.propertyName.backendPropertyName
    }

    private func bigIntLiteral(for dataType: ApiParameter.DataType, minimum: Bool) -> String {
        switch dataType {
            case .uint,
                 .uint64: minimum ? "0n" : "18446744073709551615n"
            default: minimum ? "-9223372036854775808n" : "9223372036854775807n"
        }
    }

    private func narrowBounds(for dataType: ApiParameter.DataType) -> (minimum: String, maximum: String) {
        switch dataType {
            case .int16,
                 .int16Array: ("-32768", "32767")
            case .int32,
                 .int32Array: ("-2147483648", "2147483647")
            case .uint16,
                 .uint16Array: ("0", "65535")
            case .uint32,
                 .uint32Array: ("0", "4294967295")
            default: ("0", "0")
        }
    }

    private var routePath: ApiRoutePath {
        guard case let .relative(path) = operation.path else {
            preconditionFailure("Only operations with a relative path have a route")
        }
        return ApiRoutePath(path)
    }

    /// How specific each segment of the path is: a literal segment most, then the more literal characters it has around its parameters.
    var pathSpecificity: [Int] {
        routePath.segments.map { segment in
            let literals = segment.compactMap { piece in
                switch piece {
                    case let .literal(text): text.count
                    case .placeholder: nil
                }
            }
            return literals.count == segment.count ? .max : literals.reduce(0, +)
        }
    }

    /// The path in Express's pattern syntax. `generatedRequestTarget` gives requests the same percent-encoding.
    private var routePattern: String {
        "/" + routePath.segments.map { segment in
            segment.map { piece in
                switch piece {
                    case let .literal(text):
                        text.replacingOccurrences(of: "%3B", with: ";").replacing(/[()+!:*]/) { "\\\($0.output)" }
                    case let .placeholder(name) where segment.count == 1 && name.wholeMatch(of: /[A-Za-z_][A-Za-z0-9_]*/) != nil:
                        ":\(name)"
                    case let .placeholder(name):
                        // Any name works between quotes.
                        ":\(name.backendStringLiteral)"
                }
            }
            .joined()
        }
        .joined(separator: "/") + (routePath.endsWithSlash ? "/" : "")
    }
}

extension TypeScriptBackendOperationEmitter {
    var messageChannel: ApiMessageChannel? {
        operation.response.messageChannel
    }

    var clientMessageTypeName: String {
        "\(operationTypeName)ClientMessage"
    }

    var serverMessageTypeName: String {
        "\(operationTypeName)ServerMessage"
    }

    /// The handler receives the incoming client messages and a signal, and returns the server messages; returning upgrades the connection.
    private func messageChannelHandlerDeclaration() -> String {
        """
        \(parameterInputDeclaration())
        \(messageChannelDeclarations())
        export type \(operationTypeName)Handler<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}> = (input: GeneratedHandlerInput<Bindings[\"\(handlerName)\"], \(handlerRequestType())>, context: GeneratedHandlerContext<Integration, "\(requestPolicy.rawValue)">, incoming: AsyncIterable<\(clientMessageTypeName)>, signal: AbortSignal) => GeneratedMaybePromise<\(handlerResponseType(for: operation.response))>;
        """
    }

    /// The client and server message unions, the client message decoder and the server message codec.
    private func messageChannelDeclarations() -> String {
        guard let messageChannel else {
            return ""
        }
        func union(_ messages: [ApiChannelMessage]) -> String {
            messages.map { message in
                let type = message.propertyName.backendPropertyName.backendStringLiteral
                return if let dataType = message.dataType {
                    "    | { type: \(type); data: \(models.typeDeclaration(for: dataType)) }"
                } else {
                    "    | { type: \(type) }"
                }
            }
            .joined(separator: "\n")
        }
        let decoderCases = messageChannel.clientMessages.map { message in
            let type = message.propertyName.backendPropertyName.backendStringLiteral
            let data = message.dataType.map {
                ", data: \(models.decodeExpression(for: $0, value: "message.data", schemas: schemas))"
            } ?? ""
            return """
            case \(message.rawName.backendStringLiteral):
                return { type: \(type)\(data) };
            """
        }
        let wireSchemaName = "\(serverMessageTypeName)WireSchema"
        let schemaMembers = messageChannel.serverMessages.map { message in
            let fields = ["type: z.literal(\(message.rawName.backendStringLiteral)),"]
                + (message.dataType.map { ["data: \(models.schemaExpression(for: $0)),"] } ?? [])
            return "z.object({\n\(fields.joined(separator: "\n").prepad())\n})"
        }
        let encoderCases = messageChannel.serverMessages.map { message in
            let data = message.dataType.map {
                ", data: \(models.encodeExpression(for: $0, value: "value.data", validation: .enclosingSchema, schemas: schemas))"
            } ?? ""
            return """
            case \(message.propertyName.backendPropertyName.backendStringLiteral):
                return \(wireSchemaName)().parse({ type: \(message.rawName.backendStringLiteral)\(data) });
            """
        }
        return """
        export type \(clientMessageTypeName) =
        \(union(messageChannel.clientMessages));

        export type \(serverMessageTypeName) =
        \(union(messageChannel.serverMessages));

        /** Decodes a client message by its wire name. Returns `undefined` for an undeclared type and throws on undecodable data. */
        export function decode\(clientMessageTypeName)(message: GeneratedChannelMessageEnvelope): \(clientMessageTypeName) | undefined {
            switch (message.type) {
        \(decoderCases.joined(separator: "\n").prepad(2))
                default:
                    return undefined;
            }
        }

        export const \(wireSchemaName) = lazySchema(() => z.discriminatedUnion("type", [
        \(schemaMembers.joined(separator: ",\n").prepad())
        ]));

        export function encode\(serverMessageTypeName)(value: \(serverMessageTypeName)): z.output<ReturnType<typeof \(wireSchemaName)>> {
            switch (value.type) {
        \(encoderCases.joined(separator: "\n").prepad(2))
                default:
                    throw new Error("Undeclared server message type");
            }
        }
        """
    }

    /// Runs the operation's middleware and input decoding as for any route, then hands the handler to the runtime, which upgrades
    /// the connection once the handler returns. A request that is not a handshake goes on to the ordinary routes.
    private func messageChannelRouteSource() -> String {
        let routeMiddleware = [
            "...(options?.integration?.\(requestPolicy.rawValue)?.middleware ?? [])",
            "...(options?.operationMiddleware?.\(handlerName) ?? [])",
            "generatedRequestContextMiddleware(options?.integration?.\(requestPolicy.rawValue))"
        ]
        .joined(separator: ", ")
        return """
            router.get(\(routePattern.backendStringLiteral), generatedHandshakeFilter, ...generatedGuardedMiddleware([\(routeMiddleware)]), async (request: Request, _response: Response, next: NextFunction) => {
                const upgrade = takeGeneratedUpgrade(request);
                if (!upgrade) {
                    next("route");
                    return;
                }
        \(inputDecodingSource())

                try {
                    await serveGeneratedMessageChannel(
                        messageChannels,
                        upgrade,
                        \(operationIdentifier.backendStringLiteral),
                        (incoming: AsyncIterable<\(clientMessageTypeName)>, signal: AbortSignal) => \(handlerVariable)(input, generatedRequestContext<GeneratedHandlerContext<Integration, "\(requestPolicy.rawValue)">>(request), incoming, signal),
                        decode\(clientMessageTypeName),
                        (message: \(serverMessageTypeName)) => stringifyJsonResponse(encode\(serverMessageTypeName)(message))
                    );
                } catch (error) {
                    next(generatedThrownError(error));
                }
            }, \(errorMiddlewareSource()));
        """
    }

    /// Answers `426 Upgrade Required` on a channel's path. Registered last, it only gets requests that no other route serves.
    func upgradeRequiredSource() -> String? {
        messageChannel.map { _ in
            "if (\(handlerVariable)) { router.get(\(routePattern.backendStringLiteral), generatedUpgradeRequired); }"
        }
    }
}

struct TypeScriptBackendRoutesEmitter {
    let package: ApiPackage
    let models: TypeScriptBackendModelEmitter

    func source() -> String {
        let schemas = TypeScriptBackendSchemaCache()
        let operations = package.modules.flatMap { module in
            module.definitions.flatMap { definition in
                definition.operations.compactMap { operation -> TypeScriptBackendOperationEmitter? in
                    guard case .relative = operation.path else {
                        return nil
                    }
                    return TypeScriptBackendOperationEmitter(module: module, definition: definition, operation: operation, models: models, schemas: schemas)
                }
            }
        }
        let handlers = operations.map { $0.handlerDeclaration() }.joined(separator: "\n")
        let operationIds = operations.map(\.operationIdentifier.backendStringLiteral)
        let operationIdType = operationIds.isEmpty ? "never" : "\n    | " + operationIds.joined(separator: "\n    | ")
        let fields = operations.map { $0.handlerField() }.joined(separator: "\n")
        let checks = operations.map { $0.registrationCheckSource() }.joined(separator: "\n")
        // Express serves a request with the first route that matches, so more specific routes come first. Channels come before
        // all others, because they only take handshakes, which must reach them whatever `GET` matches the same path.
        let sorted = operations.sorted { $1.pathSpecificity.lexicographicallyPrecedes($0.pathSpecificity) }
        let routes = (
            (sorted.filter { $0.messageChannel != nil } + sorted.filter { $0.messageChannel == nil }).map { $0.registrationSource() }
                + sorted.compactMap { $0.upgradeRequiredSource() }
        )
        .joined(separator: "\n")
        let publicErrorBodies = operations.flatMap { $0.operation.publicErrors.map(\.response) }.map { response -> String in
            switch response {
                case let .json(type): type.map { models.typeDeclaration(for: $0) } ?? "undefined"
                case .binary: "Uint8Array"
                case .none: "undefined"
                case .eventStream:
                    preconditionFailure("Model validation allows an event stream only as an operation's main response")
                case .messageChannel:
                    preconditionFailure("Model validation allows a message channel only as an operation's main response")
            }
        }.uniqued()
        let publicErrorBodyType = publicErrorBodies.isEmpty ? "never" : publicErrorBodies.joined(separator: " | ")
        let schemaDeclarations = schemas.source()
        let hasEventStreams = operations.contains { $0.eventStream != nil }
        let keepAliveResolution = hasEventStreams
            ? "const eventStreamKeepAliveIntervalMs = generatedEventStreamKeepAliveInterval(options?.eventStreamKeepAliveIntervalMs);\n"
            : ""
        let hasMessageChannels = operations.contains { $0.messageChannel != nil }
        let messageChannelServerCreation = hasMessageChannels
            ? "const messageChannels = createGeneratedMessageChannelServer(options?.messageChannels);\n"
            : ""
        let messageChannelOption = hasMessageChannels
            ? "\n    /** Limits and keep-alive of message channels. */\n    messageChannels?: GeneratedMessageChannelOptions | undefined;"
            : ""
        let messageChannelBinding = hasMessageChannels
            ? """


            /** Bindings of a message-channel operation: an input schema. Channel messages have no bindings. */
            export interface GeneratedMessageChannelBinding {
                input?: GeneratedSchemaBinding;
                /** Message channels have no output. */
                output?: never;
            }
            """
            : ""
        let limits = "generatedBodyLimits(options?.bodyLimits);\n"
        let bodyLimits = (checks + routes).referencedTypeScriptIdentifiers.contains("bodyLimits") ? "const bodyLimits = \(limits)" : limits
        let registrationPreamble = bodyLimits + keepAliveResolution + messageChannelServerCreation + checks + "\nconst router = express.Router({ caseSensitive: true });\n"
        let multipart = operations.contains(where: \.isMultipart) ? "Multipart" : "_Multipart"
        // A package without routes uses none of these.
        let unused = operations.isEmpty ? "_" : ""
        let declarations = """
        \(schemaDeclarations.isEmpty ? "" : schemaDeclarations + "\n\n")export type GeneratedOperationId = \(operationIdType);

        export type GeneratedSchemaBinding<Output = unknown, Input = unknown> = z.ZodType<Output, Input>;

        export interface GeneratedOperationBinding<HandlerInput = unknown, HandlerOutput = unknown, WireOutput = unknown> {
            input?: GeneratedSchemaBinding<HandlerInput>;
            output?: GeneratedSchemaBinding<WireOutput, HandlerOutput>;
        }

        /** Bindings of an event-stream operation: an input schema, and one schema per event, keyed by mapped name, that turns the handler's value into the event data. */
        export interface GeneratedEventStreamBinding<EventData = Record<string, unknown>> {
            input?: GeneratedSchemaBinding;
            /** Event streams bind each event's data instead. */
            output?: never;
            events?: { readonly [Type in keyof EventData]?: GeneratedSchemaBinding<EventData[Type]> };
        }\(messageChannelBinding)
        export type GeneratedMaybePromise<Value> = Value | Promise<Value>;

        export interface GeneratedRequestPolicy<Context = unknown> {
            readonly middleware?: readonly RequestHandler[];
            context(request: Request, response: Response): GeneratedMaybePromise<Context>;
        }

        export interface GeneratedRequestIntegration {
            readonly secured?: GeneratedRequestPolicy;
            readonly optional?: GeneratedRequestPolicy;
            readonly unsecured?: GeneratedRequestPolicy;
        }

        export type GeneratedHandlerContext<Integration, Policy extends keyof GeneratedRequestIntegration> =
            Policy extends keyof Integration
                ? Integration[Policy] extends GeneratedRequestPolicy<infer Context> ? Context : undefined
                : undefined;

        export interface GeneratedMultipartOperation {
            readonly id: string;
            readonly requiredParts: readonly string[];
            /** The most parts a request may carry under each repeated name that declares a limit. */
            readonly maxParts: Readonly<Record<string, number>>;
            /**
             * `GeneratedBodyLimits.upload`, in bytes. The route refuses a request whose `Content-Length` is larger; one
             * without `Content-Length` is the adapter's to limit.
             */
            readonly maxBodySize: number;
        }

        export interface GeneratedMultipartAdapter<Part = unknown> {
            readonly middleware: readonly RequestHandler[];
            read(request: Request, response: Response): GeneratedMaybePromise<ReadonlyMap<string, readonly Part[]>>;
        }

        export type GeneratedMultipartAdapterFactory<Part = unknown> =
            (operation: GeneratedMultipartOperation) => GeneratedMultipartAdapter<Part>;

        export interface GeneratedMultipartAdapters {
        \(operations.filter(\.isMultipart).map { "    \($0.handlerName)?: GeneratedMultipartAdapterFactory;" }.joined(separator: "\n"))
        }

        export type GeneratedMultipartAdapterPart<Factory> =
            NonNullable<Factory> extends GeneratedMultipartAdapterFactory<infer Part> ? Part : never;

        export type GeneratedMultipartBody<Part, RequiredPart extends string> = {
            readonly parts: ReadonlyMap<string, readonly Part[]>;
            readonly required: { readonly [Name in RequiredPart]: readonly [Part, ...Part[]] };
        };

        export type GeneratedPublicErrorBody = \(publicErrorBodyType);

        export interface GeneratedMappedError {
            readonly status: number;
            readonly value?: GeneratedPublicErrorBody;
            readonly headers?: Readonly<Record<string, string>>;
        }

        export interface GeneratedRouteOptions<Integration extends GeneratedRequestIntegration = {}, Multipart extends GeneratedMultipartAdapters = {}> {
            operationMiddleware?: Partial<Record<keyof GeneratedHandlers, readonly RequestHandler[]>> | undefined;
            mapError?: ((error: unknown) => GeneratedMaybePromise<GeneratedMappedError | undefined>) | undefined;
            jsonBodyParser?: RequestHandler | undefined;
            rawBodyParser?: RequestHandler | undefined;
            /** The largest request bodies of the default parsers and of multipart uploads. */
            bodyLimits?: GeneratedBodyLimits | undefined;
            integration?: Integration | undefined;
            multipart?: Multipart | undefined;
            /** Milliseconds between `: keep-alive` comments on event streams. Defaults to 15 000. */
            eventStreamKeepAliveIntervalMs?: number | undefined;\(messageChannelOption)
        }

        /**
         * The path and query of a request target, with the percent-encoding of the generated routes. Express matches literal
         * segments against the path as sent, so another spelling of `/users/me` would otherwise be served by `/users/:id`.
         *
         * Nothing is left that Express gives to `url.parse`, which spells a path in its own way: another origin, `#` or a space.
         */
        function generatedRequestTarget(target: string): string {
            // Node gives each byte of the target as one character.
            const encode = (character: string) => `%${character.charCodeAt(0).toString(16).toUpperCase().padStart(2, "0")}`;
            return target
                .replace(/^[a-z][a-z0-9+.-]*:\\/\\/[^/?#]*\\/?/i, "/")
                .replace(/^[^?]*/, (path) => path
                    .replace(/%[0-9a-f]{2}/gi, (encoded) => {
                        const character = String.fromCharCode(Number.parseInt(encoded.slice(1), 16));
                        return /[A-Za-z0-9._~!$&'()*+,;=:@-]/.test(character) ? character : encoded.toUpperCase();
                    })
                    .replace(/[^A-Za-z0-9._~!$&'()*+,;=:@/%-]/g, encode))
                .replace(/[^!-~]|#/g, encode);
        }

        export interface GeneratedSchemaBindings {
        \(operations.map { "    \($0.handlerName)?: \($0.schemaBindingType());" }.joined(separator: "\n"))
        }

        export type GeneratedHandlerInput<Binding, Default> = Binding extends { input?: infer Schema }
            ? NonNullable<Schema> extends z.ZodTypeAny ? z.output<NonNullable<Schema>> : Default
            : Default;

        export type GeneratedHandlerValue<Binding, Default> = Binding extends { output?: infer Schema }
            ? NonNullable<Schema> extends z.ZodTypeAny ? z.input<NonNullable<Schema>> | Promise<z.input<NonNullable<Schema>>> : Default | Promise<Default>
            : Default | Promise<Default>;

        export type GeneratedHandlerOutput<Binding, Default> = GeneratedHandlerValue<Binding, Default>
            | GeneratedResponse<Awaited<GeneratedHandlerValue<Binding, Default>>>
            | Promise<GeneratedResponse<Awaited<GeneratedHandlerValue<Binding, Default>>> | Awaited<GeneratedHandlerValue<Binding, Default>>>;

        export type GeneratedEventDataValue<Binding, Type extends string, Default> = Binding extends { events?: infer Events }
            ? Type extends keyof NonNullable<Events>
                ? NonNullable<NonNullable<Events>[Type]> extends z.ZodTypeAny ? z.input<NonNullable<NonNullable<Events>[Type]>> : Default
                : Default
            : Default;

        export type GeneratedWireOutput<Binding, Default> = Binding extends { output?: infer Schema }
            ? NonNullable<Schema> extends z.ZodTypeAny ? z.output<NonNullable<Schema>> : Default
            : Default;

        \(handlers)

        export interface GeneratedHandlers<\(unused)Bindings extends GeneratedSchemaBindings = {}, \(unused)Integration extends GeneratedRequestIntegration = {}, \(multipart) extends GeneratedMultipartAdapters = {}> {
        \(fields.prepad())
        }

        export function registerGeneratedRoutes<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}, Multipart extends GeneratedMultipartAdapters = {}>(app: Application, \(unused)handlers: GeneratedHandlers<Bindings, Integration, Multipart>, \(unused)bindings?: Bindings, options?: GeneratedRouteOptions<Integration, Multipart>): void {
        \((registrationPreamble + routes).prepad())
            app.use((request, response, next) => {
                const target = request.url;
                request.url = generatedRequestTarget(target);
                router(request, response, (error?: unknown) => {
                    request.url = target;
                    next(error);
                });
            });
        }
        """
        // Compilers can refuse a declaration or an import that nothing uses.
        var content = declarations
        var identifiers = declarations.referencedTypeScriptIdentifiers
        for helper in helpers where identifiers.contains(helper.name) {
            content += "\n\n\(helper.source)"
            identifiers.formUnion(helper.source.referencedTypeScriptIdentifiers)
        }
        let runtime = TypeScriptBackendRuntimeEmitter(includesMessageChannels: hasMessageChannels).source()
        let expressTypes = ["Application", "NextFunction", "Request", "RequestHandler", "Response"].filter(identifiers.contains)
        let imports = [
            "import express, { \(expressTypes.map { "type \($0)" }.joined(separator: ", ")) } from \"express\";",
            "import { z } from \"zod\";"
        ]
            + runtime.exportedTypeScriptNames.intersection(identifiers)
            .typeScriptStatements("import", types: runtime.exportedTypeScriptTypeNames, from: "\"./runtime.js\"")
            + (identifiers.contains("Models") ? ["import * as Models from \"./models.js\";"] : [])
        return """
        // Generated code. Do not edit.

        \(imports.joined(separator: "\n"))

        \(content)
        """
    }

    /// The functions and constants that only some routes use. Each one comes before those that it uses.
    private var helpers: [(name: String, source: String)] {
        [
            (name: "generatedHandshakeFilter", source: """
            /** Leaves every request that is not a handshake to the routes after a message channel. */
            const generatedHandshakeFilter: RequestHandler = (request, _response, next) => {
                if (isGeneratedHandshake(request)) {
                    next();
                } else {
                    next("route");
                }
            };
            """),
            (name: "generatedUpgradeRequired", source: """
            const generatedUpgradeRequired: RequestHandler = (_request, response) => {
                response.status(426).set({ Connection: "Upgrade", Upgrade: "websocket" }).end();
            };
            """),
            (name: "generatedRequestContextMiddleware", source: """
            function generatedRequestContextMiddleware(policy: GeneratedRequestPolicy | undefined): RequestHandler {
                return async (request, response, next) => {
                    const context = policy ? await policy.context(request, response) : undefined;
                    if (response.headersSent || response.writableEnded) {
                        return;
                    }
                    generatedRequestContexts.set(request, context);
                    next();
                };
            }
            """),
            (name: "generatedRequestContext", source: """
            function generatedRequestContext<Context>(request: Request): Context {
                return generatedRequestContexts.get(request) as Context;
            }
            """),
            (name: "generatedRequestContexts", source: """
            const generatedRequestContexts = new WeakMap<Request, unknown>();
            """),
            (name: "generatedGuardedMiddleware", source: """
            /** Makes everything `middleware` throws or rejects with end the request with an error. */
            function generatedGuardedMiddleware(middleware: readonly RequestHandler[]): RequestHandler[] {
                return middleware.map((handler) => async (request, response, next) => {
                    try {
                        await handler(request, response, next);
                    } catch (error) {
                        next(generatedThrownError(error));
                    }
                });
            }
            """),
            (name: "generatedThrownError", source: """
            /**
             * The error to pass to `next` for a thrown value. Express continues with the request on an empty value, and skips the
             * route on `"route"` and `"router"`, so those become an `Error` with the thrown value as its `cause`.
             */
            function generatedThrownError(error: unknown): unknown {
                return !error || error === "route" || error === "router"
                    ? new Error("The request failed without an error", { cause: error })
                    : error;
            }
            """),
            (name: "generatedLimitedMultipartParts", source: """
            function generatedLimitedMultipartParts<Part>(
                parts: ReadonlyMap<string, readonly Part[]>,
                maxParts: Readonly<Record<string, number>>
            ): ReadonlyMap<string, readonly Part[]> {
                for (const [name, maximum] of Object.entries(maxParts)) {
                    if ((parts.get(name)?.length ?? 0) > maximum) {
                        throw new Error(`Too many multipart parts: ${name}`);
                    }
                }
                return parts;
            }
            """),
            (name: "generatedRequiredMultipartPart", source: """
            function generatedRequiredMultipartPart<Part>(parts: ReadonlyMap<string, readonly Part[]>, name: string): readonly [Part, ...Part[]] {
                const values = parts.get(name);
                if (!values || values.length === 0) {
                    throw new Error(`Missing multipart part: ${name}`);
                }
                return values as readonly [Part, ...Part[]];
            }
            """)
        ]
    }
}

private extension Array where Element: Hashable {
    func uniqued() -> [Element] {
        var seen: Set<Element> = []
        return filter { seen.insert($0).inserted }
    }
}
