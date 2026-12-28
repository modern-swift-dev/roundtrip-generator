import Foundation
import GeneratorBuilder
import GeneratorModels
import KotlinSupport

// swiftlint:disable file_length
struct KotlinAndroidApiMocksEmitter {
    let package: ApiPackage
    let options: KotlinAndroidGeneratorOptions

    init(package: ApiPackage, options: KotlinAndroidGeneratorOptions = .init()) {
        self.package = package
        self.options = options
    }

    func write(url: URL) throws {
        let fileURL = url.appendingPathComponent("ApiModulesMocks.kt")
        try kotlinCode().toString().data(using: .utf8)?.write(to: fileURL, options: [.atomic])
    }

    func kotlinCode(packageName: String? = nil) -> any Node {
        let targetPackage = packageName ?? options.basePackage
        return KotlinAndroidFileEmitter.renderNode(
            packageName: targetPackage,
            imports: Array(imports(currentPackage: targetPackage)),
            body: declaration(),
        )
    }

    private func declaration() -> any Node {
        let modules = package.referencedModules + package.modules
        let modulesWithDefinitions = modules.filter { !$0.definitions.isEmpty }
        return Block {
            modulesWithDefinitions.flatMap { module in
                module.definitions.map { mockDeclaration(module: module, definition: $0).toString() }
            }
            .joined(separator: "\n\n")
            NewLine()
            apiModulesMocksDeclaration(modules: modulesWithDefinitions)
            if hasMessageChannels {
                NewLine()
                testMessageChannelDeclaration
            }
        }
    }

    private var hasMessageChannels: Bool {
        (package.referencedModules + package.modules)
            .flatMap(\.definitions)
            .flatMap(\.operations)
            .contains { $0.response.messageChannel != nil }
    }

    /// The channel a message channel operation's mock handler returns: it records what the code under test sends
    /// and lets the test play the server's side.
    private var testMessageChannelDeclaration: String {
        """
        /**
         * A message channel for tests: it records the client messages sent through it in [sent], while [emit] and
         * [close] play the server's side.
         */
        class TestMessageChannel<C : Any, S : Any> : MessageChannel<C, S> {
            private val messages = Channel<S>(Channel.UNLIMITED)
            private val sentMessages = mutableListOf<C>()

            @Volatile private var ending: MessageChannelClosedException? = null

            /** The client messages sent so far, in order. */
            val sent: List<C>
                get() = synchronized(sentMessages) { sentMessages.toList() }

            override val incoming: Flow<S> =
                flow {
                    for (message in messages) emit(message)
                    ending?.takeIf { it.code != 1000 }?.let { throw ApiError.Transport(it) }
                }

            override suspend fun send(message: C) {
                ending?.let { throw ApiError.Transport(it) }
                synchronized(sentMessages) { sentMessages += message }
            }

            override fun close() = close(1000)

            /** Delivers a server message to [incoming]. */
            fun emit(message: S) {
                check(messages.trySend(message).isSuccess) { "The message channel is closed" }
            }

            /** Closes the channel as the server would: `1000` completes [incoming] and any other code fails it. */
            @Synchronized
            fun close(
                code: Int,
                reason: String = "",
            ) {
                if (ending != null) return
                ending = MessageChannelClosedException(code, reason)
                messages.close()
            }
        }
        """
    }

    private func mockDeclaration(module: ApiModule, definition: ApiService) -> any Node {
        let methods = definition.operations.flatMap { operation in
            [callStorage(operation: operation), handlerStorage(operation: operation), mockMethod(operation: operation)]
        }
        let pagedMethods = definition.operations
            .filter { KotlinAndroidOperationEmitter(operation: $0, options: options).hasPagedResultsResponse }
            .flatMap { operation in
                [
                    nextPageCallStorage(operation: operation),
                    nextPageHandlerStorage(operation: operation),
                    nextPageMockMethod(operation: operation)
                ]
            }

        let declaration = Block {
            "class \(definition.kotlinApiTypeName(moduleName: module.name))Mock : \(definition.kotlinApiTypeName(moduleName: module.name)) {"
            Indentation {
                (methods + pagedMethods + [resetMockFunction(definition: definition)])
                    .map { $0.toString() }
                    .joined(separator: "\n\n")
            }
            "}"
        }
        var code = declaration.toString()
        for operation in definition.operations {
            for nestedType in ["Request", "Event", "ClientMessage", "ServerMessage"] {
                code = code.replacingOccurrences(
                    of: "\(operation.kotlinOperationTypeName).\(nestedType)",
                    with: "\(packageName(module: module, definition: definition)).\(operation.kotlinOperationTypeName).\(nestedType)",
                )
            }
        }
        return code
    }

    private func callStorage(operation: ApiOperation) -> any Node {
        if operation.request.mockRequiresProgress {
            return Block {
                "data class \(operation.kotlinOperationTypeName)Call("
                Indentation {
                    "val request: \(operation.kotlinOperationTypeName).Request,"
                    "val progress: ApiProgress?,"
                }
                ")"
                "val \(operation.kotlinMethodName.replacingOccurrences(of: "`", with: ""))Calls = mutableListOf<\(operation.kotlinOperationTypeName)Call>()"
            }
        }
        return "val \(operation.kotlinMethodName.replacingOccurrences(of: "`", with: ""))Calls = mutableListOf<\(operation.kotlinOperationTypeName).Request>()"
    }

    private func handlerStorage(operation: ApiOperation) -> any Node {
        let suspendModifier = operation.kotlinAndroidIsSuspending ? "suspend " : ""
        let returnType = operation.response.messageChannel == nil
            ? operation.kotlinAndroidServiceReturnType(options: options)
            : "TestMessageChannel<\(operation.kotlinOperationTypeName).ClientMessage, \(operation.kotlinOperationTypeName).ServerMessage>"
        if operation.request.mockRequiresProgress {
            return """
            var \(operation.kotlinMethodName.replacingOccurrences(of: "`", with: ""))Handler: \(suspendModifier)(\(operation.kotlinOperationTypeName).Request, ApiProgress?) -> \(returnType) = { _, _ ->
                error("No mock handler for \(operation.kotlinMethodName)")
            }
            """
        }
        return """
        var \(operation.kotlinMethodName.replacingOccurrences(of: "`", with: ""))Handler: \(suspendModifier)(\(operation.kotlinOperationTypeName).Request) -> \(returnType) = {
            error("No mock handler for \(operation.kotlinMethodName)")
        }
        """
    }

    private func mockMethod(operation: ApiOperation) -> any Node {
        let emitter = KotlinAndroidOperationEmitter(operation: operation, options: options)
        if operation.request.mockRequiresProgress {
            return """
            override \(emitter.serviceMethodDeclaration(includeProgressDefault: false)) {
                \(emitter.requestConstruction())
                this.\(operation.kotlinMethodName.replacingOccurrences(of: "`", with: ""))Calls += \(operation.kotlinOperationTypeName)Call(request, progress)
                return this.\(operation.kotlinMethodName.replacingOccurrences(of: "`", with: ""))Handler(request, progress)
            }
            """
        }
        return """
        override \(emitter.serviceMethodDeclaration(includeProgressDefault: false)) {
                \(emitter.requestConstruction())
            this.\(operation.kotlinMethodName.replacingOccurrences(of: "`", with: ""))Calls += request
            return this.\(operation.kotlinMethodName.replacingOccurrences(of: "`", with: ""))Handler(request)
        }
        """
    }

    private func nextPageCallStorage(operation: ApiOperation) -> any Node {
        """
        data class \(nextPageName(operation: operation).kotlinTypeName)Call(
            val currentPage: \(operation.response.dataType?.kotlinTypeDeclaration(mappings: options.typeMappings) ?? "Unit"),
            val request: \(operation.kotlinOperationTypeName).Request,
        )
        val \(nextPageName(operation: operation))Calls = mutableListOf<\(nextPageName(operation: operation).kotlinTypeName)Call>()
        """
    }

    private func nextPageHandlerStorage(operation: ApiOperation) -> any Node {
        """
        var \(nextPageName(operation: operation))Handler: suspend (
            \(operation.response.dataType?.kotlinTypeDeclaration(mappings: options.typeMappings) ?? "Unit"),
            \(operation.kotlinOperationTypeName).Request,
        ) -> \(operation.kotlinAndroidServiceReturnType(options: options)) = { _, _ ->
            error("No mock handler for getNextPage")
        }
        """
    }

    private func nextPageMockMethod(operation: ApiOperation) -> any Node {
        let emitter = KotlinAndroidOperationEmitter(operation: operation, options: options)
        return """
        override \(emitter.nextPageMethodDeclaration(includeDefaults: false)) {
            \(emitter.requestConstruction())
            this.\(nextPageName(operation: operation))Calls += \(nextPageName(operation: operation).kotlinTypeName)Call(currentPage, request)
            return this.\(nextPageName(operation: operation))Handler(currentPage, request)
        }
        """
    }

    private func resetMockFunction(definition: ApiService) -> any Node {
        let resets = definition.operations.flatMap { operation in
            [
                "\(operation.kotlinMethodName.replacingOccurrences(of: "`", with: ""))Calls.clear()",
                "\(operation.kotlinMethodName.replacingOccurrences(of: "`", with: ""))Handler = \(resetHandler(operation: operation))"
            ] + (
                KotlinAndroidOperationEmitter(operation: operation, options: options).hasPagedResultsResponse
                    ? [
                        "\(nextPageName(operation: operation))Calls.clear()",
                        "\(nextPageName(operation: operation))Handler = { _, _ -> error(\"No mock handler for getNextPage\") }"
                    ]
                    : []
            )
        }
        return Block {
            "fun resetMock() {"
            Indentation {
                NodeList(resets)
            }
            "}"
        }
    }

    private func resetHandler(operation: ApiOperation) -> String {
        if operation.request.mockRequiresProgress {
            return "{ _, _ -> error(\"No mock handler for \(operation.kotlinMethodName)\") }"
        }
        return "{ error(\"No mock handler for \(operation.kotlinMethodName)\") }"
    }

    private func apiModulesMocksDeclaration(modules: [ApiModule]) -> any Node {
        let apiProperties = modules.flatMap { module in
            module.definitions.map { definition in
                "lateinit var \(mockPropertyName(module: module, definition: definition)): \(definition.kotlinApiTypeName(moduleName: module.name))Mock"
            }
        }
        let moduleProperties = modules.map { "lateinit var \($0.kotlinModulePropertyName): \($0.kotlinApiModuleTypeName)" }
        let apiSetups = modules.flatMap { module in
            module.definitions.map { definition in
                "\(mockPropertyName(module: module, definition: definition)) = \(definition.kotlinApiTypeName(moduleName: module.name))Mock()"
            }
        }
        let moduleSetups = modules.map { module in
            let args = module.definitions
                .map { "\($0.kotlinApiPropertyName) = \(mockPropertyName(module: module, definition: $0))" }
                .joined(separator: ", ")
            return "\(module.kotlinModulePropertyName) = \(module.kotlinApiModuleTypeName)(\(args))"
        }
        let apiModulesArgs = modules
            .map { "\($0.kotlinModulePropertyName) = \($0.kotlinModulePropertyName)" }
            .joined(separator: ", ")
        let apiResets = modules.flatMap { module in
            module.definitions.map { "\(mockPropertyName(module: module, definition: $0)).resetMock()" }
        }

        return Block {
            "class ApiModulesMocks {"
            Indentation {
                NodeList(apiProperties)
                NodeList(moduleProperties)
                if package.generateApiModules {
                    "lateinit var apiModules: ApiModules"
                }
                NewLine()
                "fun setUp() {"
                Indentation {
                    NodeList(apiSetups)
                    NodeList(moduleSetups)
                    if package.generateApiModules {
                        "apiModules = ApiModules(\(apiModulesArgs))"
                    }
                }
                "}"
                NewLine()
                "fun tearDown() {"
                Indentation {
                    NodeList(apiResets)
                }
                "}"
            }
            "}"
        }
    }

    private func nextPageName(operation: ApiOperation) -> String {
        "getNextPageFor\(operation.kotlinOperationTypeName)".kotlinPropertyName
    }

    private func mockPropertyName(module: ApiModule, definition: ApiService) -> String {
        "\(module.name)\(definition.name)Api".kotlinPropertyName
    }

    private func imports(currentPackage: String) -> Set<String> {
        var imports: Set<String> = []
        let modules = package.referencedModules + package.modules
        if package.generateApiModules, options.basePackage != currentPackage {
            imports.insert("\(options.basePackage).ApiModules")
        }
        for module in modules where !module.definitions.isEmpty {
            if options.basePackage != currentPackage {
                imports.insert("\(options.basePackage).\(module.kotlinApiModuleTypeName)")
            }
            for definition in module.definitions {
                let definitionPackage = packageName(module: module, definition: definition)
                imports.insert("\(definitionPackage).\(definition.kotlinApiTypeName(moduleName: module.name))")
                for operation in definition.operations {
                    if operation.request.mockRequiresProgress {
                        imports.formUnion(runtimeImports(["ApiProgress"], currentPackage: currentPackage))
                    }
                    imports.formUnion(runtimeImports(["ApiOperationResult", "ApiResponse"], currentPackage: currentPackage))
                    if operation.response.eventStream != nil {
                        imports.formUnion(runtimeImports(["StreamMessage"], currentPackage: currentPackage))
                        imports.insert("kotlinx.coroutines.flow.Flow")
                    }
                    if operation.response.messageChannel != nil {
                        imports.formUnion(runtimeImports(["ApiError", "MessageChannel", "MessageChannelClosedException"], currentPackage: currentPackage))
                        imports.formUnion(["kotlinx.coroutines.channels.Channel", "kotlinx.coroutines.flow.Flow", "kotlinx.coroutines.flow.flow"])
                    }
                    var inputTypes: [ApiTypeSchema] = [operation.request.dataType].compactMap(\.self)
                    for parameter in operation.expandedParameters {
                        imports.formUnion(parameter.dataType.kotlinOperationImports(mappings: options.typeMappings))
                        switch parameter.dataType {
                            case let .stringEnumValue(type, _),
                                 let .stringEnumArray(type, _),
                                 let .intEnumValue(type, _),
                                 let .intEnumArray(type, _):
                                inputTypes.append(type)
                            default: break
                        }
                    }
                    for inputType in inputTypes {
                        imports.formUnion(inputType.kotlinTypeImports(mappings: options.typeMappings))
                    }
                    imports.formUnion(runtimeImports(["ApiUploadSource", "MultipartBody"], currentPackage: currentPackage))
                    if let responseType = operation.response.dataType {
                        imports.formUnion(responseType.kotlinTypeImports(mappings: options.typeMappings))
                    }
                }
            }
        }
        return imports
    }

    private func runtimeImports(_ names: [String], currentPackage: String) -> Set<String> {
        guard currentPackage != options.runtimePackage else {
            return []
        }
        return Set(names.map { "\(options.runtimePackage).\($0)" })
    }

    private func packageName(module: ApiModule, definition: ApiService? = nil) -> String {
        var segments = [options.basePackage]
        if !module.name.isEmpty {
            segments.append(module.name.kotlinPackageSegment)
        }
        if let definition {
            segments.append(definition.name.kotlinPackageSegment)
        }
        return segments.joined(separator: ".")
    }
}

private extension ApiRequestBody {
    var mockRequiresProgress: Bool {
        switch self {
            case .binary,
                 .file,
                 .multiPart:
                true
            default:
                false
        }
    }
}
