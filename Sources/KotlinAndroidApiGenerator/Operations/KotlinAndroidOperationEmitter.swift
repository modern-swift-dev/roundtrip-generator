import Foundation
import GeneratorBuilder
import GeneratorModels
import KotlinSupport

struct KotlinAndroidOperationEmitter {
    let operation: ApiOperation
    let options: KotlinAndroidGeneratorOptions

    init(operation: ApiOperation, options: KotlinAndroidGeneratorOptions = .init()) {
        self.operation = operation
        self.options = options
    }

    func kotlinCode(packageName: String? = nil, imports: [String] = []) -> any Node {
        KotlinAndroidFileEmitter.renderNode(
            packageName: packageName,
            imports: Array(Set(imports).union(operation.kotlinOperationImports(mappings: options.typeMappings))),
            body: operationDeclaration(),
        )
    }

    func operationDeclaration() -> any Node {
        Block {
            "object \(operation.kotlinOperationTypeName) {"
            Indentation {
                requestDeclaration()
                if let stream = operation.response.eventStream {
                    NewLine()
                    eventDeclaration(stream)
                }
                if let channel = operation.response.messageChannel {
                    NewLine()
                    messageTypeDeclarations(channel: channel)
                }
            }
            "}"
        }
    }

    func serviceMethodDeclaration(includeProgressDefault: Bool = true) -> String {
        methodSignature(name: operation.kotlinMethodName, parameters: serviceParameters(includeDefaults: includeProgressDefault))
    }

    func nextPageMethodDeclaration(includeDefaults: Bool = true) -> String {
        let responseType = operation.response.dataType?.kotlinTypeDeclaration(mappings: options.typeMappings) ?? "Unit"
        return methodSignature(
            name: "getNextPageFor\(operation.kotlinOperationTypeName)",
            parameters: ["currentPage: \(responseType)"] + serviceParameters(includeDefaults: includeDefaults, includeProgress: false),
        )
    }

    private func methodSignature(name: String, parameters: [String]) -> String {
        let modifier = operation.kotlinAndroidIsSuspending ? "suspend fun" : "fun"
        return Block {
            "\(modifier) \(name)("
            Indentation { NodeList(parameters.map { "\($0)," as any Node }) }
            "): \(operation.kotlinAndroidServiceReturnType(options: options))"
        }.toString()
    }

    private func serviceParameters(includeDefaults: Bool, includeProgress: Bool = true) -> [String] {
        let runtime = operation.path.isRuntime ? ["requestUrl: String"] : []
        let properties = operation.expandedParameters.map(requestProperty) + requestBodyProperty() + lastEventIdProperty()
        var parameters = runtime + properties.map { property in
            let declaration = String(property.dropFirst(4))
            return includeDefaults ? declaration : String(declaration.components(separatedBy: " =")[0])
        }
        if includeProgress, operation.request.requiresProgress {
            parameters.append("progress: ApiProgress?" + (includeDefaults ? " = null" : ""))
        }
        return parameters
    }

    func requestConstruction() -> String {
        let runtime = operation.path.isRuntime ? ["requestUrl"] : []
        let parameters = operation.expandedParameters.map(\.propertyName.kotlinPropertyName)
        let body = operation.request.hasBody ? ["body"] : []
        let lastEventId = isResumable ? ["lastEventId"] : []
        let arguments = (runtime + parameters + body + lastEventId).map { "\($0) = \($0)" }.joined(separator: ", ")
        return "val request = \(operation.kotlinOperationTypeName).Request(\(arguments))"
    }

    func serviceMethodImplementation() -> any Node {
        if operation.response.eventStream != nil {
            return streamMethodImplementation()
        }
        if operation.response.messageChannel != nil {
            return messageChannelMethodImplementation()
        }
        let requestArgument = operation.security == .unsecured ? "request" : "adaptedRequest"
        var callArguments = ["request = \(requestArgument)"]
        if operation.request.requiresProgress {
            callArguments.append("progress = progress")
        }
        if let responseType = operation.response.dataType {
            callArguments.append("responseType = \(responseTypeExpression(responseType, mimeType: operation.response.mimeType))")
        }
        callArguments.append("validStatusCodes = setOf(\(validStatusCodes.map(String.init).joined(separator: ", ")))")

        let argumentNodes = callArguments.map { argument in
            "\(argument)," as any Node
        }
        let executeMethod = operation.request.isMultipart ? "postMultipart" : (operation.request.isUpload ? "upload" : "execute")

        return Block {
            "override \(serviceMethodDeclaration(includeProgressDefault: false)) {"
            Indentation {
                requestConstruction()
                if operation.security != .unsecured {
                    "val adaptedRequest = \(adaptedRequestExpression)"
                }
                "return client.\(executeMethod)("
                Indentation {
                    NodeList(argumentNodes)
                }
                ")"
            }
            "}"
        }
    }

    private func streamMethodImplementation() -> any Node {
        let requestArgument = operation.security == .unsecured ? "request" : "adaptedRequest"
        var callArguments = [
            "request = \(requestArgument),",
            "events = \(operation.kotlinOperationTypeName).Event.streamEvents,",
            "validStatusCodes = setOf(\(validStatusCodes.map(String.init).joined(separator: ", "))),"
        ]
        if operation.request.requiresProgress {
            callArguments.append("progress = progress,")
        }
        return Block {
            "override \(serviceMethodDeclaration(includeProgressDefault: false)) ="
            Indentation {
                "flow {"
                Indentation {
                    requestConstruction()
                    if operation.security != .unsecured {
                        "val adaptedRequest = \(adaptedRequestExpression)"
                    }
                    "val messages ="
                    Indentation {
                        "client.stream("
                        Indentation {
                            NodeList(callArguments.map { $0 as any Node })
                        }
                        ")"
                    }
                    isResumable ? "emitAll(messages)" : "emitAll(messages.map { it.event })"
                }
                "}"
            }
        }
    }

    private var isResumable: Bool {
        operation.response.eventStream?.resumable == true
    }

    var validStatusCodes: [Int] {
        guard operation.response.dataType != nil else {
            return operation.clientAcceptableStatuses
        }
        return operation.clientAcceptableStatuses.filter { !$0.isHttpBodylessStatus }
    }

    /// The `ApiResponseType` that decodes a JSON body of `dataType`. A bare `ByteArray` is a base64 string in
    /// JSON, which the serializer kotlinx.serialization derives for `ByteArray` does not read.
    func responseTypeExpression(_ dataType: ApiTypeSchema, mimeType: String) -> String {
        let typeDeclaration = dataType.kotlinTypeDeclaration(mappings: options.typeMappings)
        let serializer = dataType.usesDirectKotlinByteArraySerializer ? "ByteArrayBase64Serializer" : "serializer()"
        return "ApiResponseType<\(typeDeclaration)>(typeName = \(typeDeclaration.kotlinStringLiteral), mimeType = \(mimeType.kotlinStringLiteral), serializer = \(serializer))"
    }

    var hasPagedResultsResponse: Bool {
        guard case let .genericReference(typeName, _) = operation.response.dataType else {
            return false
        }
        return typeName == "PagedResults"
    }

    func nextPageMethodImplementation() -> any Node {
        let responseType = operation.response.dataType.map { responseTypeExpression($0, mimeType: operation.response.mimeType) }
            ?? "ApiResponseType<Unit>(typeName = \"Unit\", mimeType = \(operation.response.mimeType.kotlinStringLiteral), serializer = serializer())"
        let requestArgument = operation.security == .unsecured ? "request" : "adaptedRequest"

        return Block {
            "override \(nextPageMethodDeclaration(includeDefaults: false)) {"
            Indentation {
                requestConstruction()
                "val next = currentPage.next ?: throw ApiError.InvalidUrl"
                if operation.security != .unsecured {
                    "val adaptedRequest = \(adaptedRequestExpression)"
                }
                "return client.execute("
                Indentation {
                    "request = NextPageRequest("
                    Indentation {
                        "requestUrl = next,"
                        "headers = \(requestArgument).toApiRequest().headers,"
                    }
                    "),"
                    "responseType = \(responseType),"
                    "validStatusCodes = setOf(\(validStatusCodes.map(String.init).joined(separator: ", "))),"
                }
                ")"
            }
            "}"
        }
    }

    var adaptedRequestExpression: String {
        switch operation.security {
            case .unsecured:
                "request"
            case .optional:
                "request.copy(apiKey = request.apiKey?.takeIf { it.isNotBlank() } ?: client.apiKey())"
            case .secured:
                "request.copy(apiKey = request.apiKey?.takeIf { it.isNotBlank() } ?: client.requireApiKey())"
        }
    }

    private func eventDeclaration(_ stream: ApiEventStream) -> any Node {
        let cases = stream.events.map { event in
            guard let dataType = event.dataType else {
                return "data object \(event.kotlinTypeName) : Event"
            }
            return Block {
                "data class \(event.kotlinTypeName)("
                Indentation {
                    "val data: \(dataType.kotlinTypeDeclaration(mappings: options.typeMappings)),"
                }
                ") : Event"
            }
            .toString()
        }
        let descriptors = stream.events.map { event in
            guard let dataType = event.dataType else {
                return "ApiStreamEventType.Empty(\(event.rawName.kotlinStringLiteral), \(event.kotlinTypeName))," as any Node
            }
            let serializer = dataType.usesDirectKotlinByteArraySerializer
                ? "ByteArrayBase64Serializer"
                : "serializer<\(dataType.kotlinTypeDeclaration(mappings: options.typeMappings))>()"
            return "ApiStreamEventType.Data(\(event.rawName.kotlinStringLiteral), \(serializer)) { \(event.kotlinTypeName)(it) }," as any Node
        }
        return Block {
            "sealed interface Event {"
            Indentation {
                cases.joined(separator: "\n\n")
                NewLine()
                "companion object {"
                Indentation {
                    "internal val streamEvents: List<ApiStreamEventType<Event>> ="
                    Indentation {
                        "listOf("
                        Indentation {
                            NodeList(descriptors)
                        }
                        ")"
                    }
                }
                "}"
            }
            "}"
        }
    }

    private func requestDeclaration() -> any Node {
        let constructor = requestConstructor()
        let members = requestMembers()
        if constructor.isEmpty {
            return Block {
                "class Request : ApiRequestConvertible {"
                Indentation {
                    members
                }
                "}"
            }
        }
        if members.isEmpty {
            return Block {
                "data class Request("
                Indentation {
                    constructor
                }
                ") : ApiRequestConvertible"
            }
        }

        return Block {
            "data class Request("
            Indentation {
                constructor
            }
            ") : ApiRequestConvertible {"
            Indentation {
                members
            }
            "}"
        }
    }

    private func requestConstructor() -> String {
        let runtimePathProperty = operation.path.isRuntime ? ["val requestUrl: String"] : []
        let parameterProperties = operation.expandedParameters.map(requestProperty)
        let bodyProperty = requestBodyProperty()
        return (runtimePathProperty + parameterProperties + bodyProperty + lastEventIdProperty())
            .map { "\($0)," }
            .joined(separator: "\n")
    }

    private func requestProperty(for parameter: ApiParameter) -> String {
        let isNullable = !parameter.isRequired || isGeneratedApiKeyParameter(parameter)
        let nullable = isNullable ? "?" : ""
        let defaultValue = requestDefaultValue(for: parameter)
        return "val \(parameter.propertyName.kotlinPropertyName): \(parameter.dataType.kotlinOperationTypeDeclaration(mappings: options.typeMappings))\(nullable)\(defaultValue)"
    }

    private func requestDefaultValue(for parameter: ApiParameter) -> String {
        if isGeneratedApiKeyParameter(parameter) {
            return " = null"
        }
        if !parameter.isRequired {
            return kotlinDefaultAssignment(parameter.dataType.kotlinOperationDefaultValue(mappings: options.typeMappings) ?? "null")
        }
        if let value = parameter.dataType.kotlinOperationDefaultValue(mappings: options.typeMappings) {
            return kotlinDefaultAssignment(value)
        }
        return ""
    }

    private func kotlinDefaultAssignment(_ value: String) -> String {
        if value.contains("\n") {
            return " =\n\(value.prepad(1))"
        }
        return " = \(value)"
    }

    private func requestBodyProperty() -> [String] {
        switch operation.request {
            case .none:
                []
            case .binary:
                ["val body: ByteArray"]
            case .file:
                ["val body: ApiUploadSource"]
            case .multiPart:
                ["val body: MultipartBody = MultipartBody()"]
            case let .json(type):
                type.map { ["val body: \($0.kotlinTypeDeclaration(mappings: options.typeMappings))"] } ?? []
        }
    }

    private func lastEventIdProperty() -> [String] {
        isResumable ? ["val lastEventId: String? = null"] : []
    }

    private func requestMembers() -> String {
        [
            binaryRequestEqualityMembers(),
            multipartSetters(),
            apiRequestConvertible(),
            pathFunction(),
            queryParametersFunction(),
            headersFunction()
        ]
        .filter { !$0.isEmpty }
        .joined(separator: "\n\n")
    }

    private func binaryRequestEqualityMembers() -> String {
        guard operation.request.isBinary else {
            return ""
        }
        let properties = requestComparableProperties()
        return [
            requestEqualsFunction(properties: properties),
            requestHashCodeFunction(properties: properties)
        ]
        .joined(separator: "\n\n")
    }

    private func requestComparableProperties() -> [(
        name: String,
        nullable: Bool,
        isByteArray: Bool,
    )] {
        let runtimePathProperty = operation.path.isRuntime
            ? [(name: "requestUrl", nullable: false, isByteArray: false)] : []
        let parameterProperties = operation.expandedParameters.map { parameter in
            (
                name: parameter.propertyName.kotlinPropertyName,
                nullable: !parameter.isRequired || isGeneratedApiKeyParameter(parameter),
                isByteArray: false,
            )
        }
        return runtimePathProperty + parameterProperties + [(name: "body", nullable: false, isByteArray: true)]
    }

    private func requestEqualsFunction(
        properties: [(name: String, nullable: Bool, isByteArray: Bool)],
    ) -> String {
        Block {
            "override fun equals(other: Any?): Boolean {"
            Indentation {
                "if (this === other) return true"
                "if (other !is Request) return false"
                for property in properties {
                    if property.isByteArray {
                        "if (!\(property.name).contentEquals(other.\(property.name))) return false"
                    } else {
                        "if (\(property.name) != other.\(property.name)) return false"
                    }
                }
                "return true"
            }
            "}"
        }
        .toString()
    }

    private func requestHashCodeFunction(
        properties: [(name: String, nullable: Bool, isByteArray: Bool)],
    ) -> String {
        guard let firstProperty = properties.first else {
            return "override fun hashCode(): Int = 0"
        }
        let remainingProperties = properties.dropFirst()
        return Block {
            "override fun hashCode(): Int {"
            Indentation {
                "var result = \(requestHashCodeExpression(firstProperty))"
                for property in remainingProperties {
                    "result = 31 * result + \(requestHashCodeExpression(property))"
                }
                "return result"
            }
            "}"
        }
        .toString()
    }

    private func requestHashCodeExpression(
        _ property: (name: String, nullable: Bool, isByteArray: Bool),
    ) -> String {
        if property.isByteArray {
            return property.nullable
                ? "(\(property.name)?.contentHashCode() ?: 0)"
                : "\(property.name).contentHashCode()"
        }
        return property.nullable
            ? "(\(property.name)?.hashCode() ?: 0)"
            : "\(property.name).hashCode()"
    }

    private func multipartSetters() -> String {
        guard case let .multiPart(parts) = operation.request else {
            return ""
        }
        let setters = parts.map { part in
            Block {
                "fun with\(part.capitalCased)(part: MultipartBody.Part): Request ="
                Indentation {
                    "copy(body = body.copy(parts = body.parts + (\(part.kotlinStringLiteral) to part), additionalParts = body.additionalParts.filterNot { it.first == \(part.kotlinStringLiteral) }))"
                }
                "fun append\(part.capitalCased)(part: MultipartBody.Part): Request ="
                Indentation {
                    "if (body.parts.containsKey(\(part.kotlinStringLiteral))) copy(body = body.copy(additionalParts = body.additionalParts + (\(part.kotlinStringLiteral) to part))) else with\(part.capitalCased)(part)"
                }
            }
            .toString() as any Node
        }
        return Block {
            setters.map { $0.toString() }.joined(separator: "\n\n")
        }
        .toString()
    }

    private func apiRequestConvertible() -> String {
        let body: String
        if case let .multiPart(parts) = operation.request, !operation.optionalMultipartParts.isEmpty {
            let required = parts.filter { !operation.optionalMultipartParts.contains($0) }
            let checks = required.map { "require(body.parts.containsKey(\($0.kotlinStringLiteral)))" }
            body = checks.isEmpty ? "body" : "body.also { \(checks.joined(separator: "; ")) }"
        } else {
            body = operation.request.hasBody ? "body" : "null"
        }
        let bodyType = operation.request.bodyTypeExpression(options: options)
        let contentType = operation.request.hasBody ? operation.request.mimeType.map(\.kotlinStringLiteral) ?? "null" : "null"
        return Block {
            "override fun toApiRequest(): ApiRequest ="
            Indentation {
                "ApiRequest("
                Indentation {
                    "method = \(operation.method.httpMethod.kotlinStringLiteral),"
                    "path = requestPath(),"
                    "queryParameters = queryParameters(),"
                    "headers = headers(),"
                    "body = \(body),"
                    "bodyType = \(bodyType),"
                    "contentType = \(contentType),"
                    "accept = \(operation.response.mimeType.kotlinStringLiteral),"
                }
                ")"
            }
        }
        .toString()
    }

    private func pathFunction() -> String {
        switch operation.path {
            case .runtime:
                Block {
                    "private fun requestPath(): ApiRequestPath = ApiRequestPath.Runtime(requestUrl = requestUrl)"
                }
                .toString()
            case let .relative(path):
                fixedPathFunction(path: normalizedRelativePath(path), pathType: "Relative")
            case let .absolute(path):
                fixedPathFunction(path: path, pathType: "Absolute")
        }
    }

    private func fixedPathFunction(path: String, pathType: String) -> String {
        let argumentName = pathType == "Absolute" ? "url" : "path"
        let pathParameters = operation.expandedParameters.filter { $0.location == .path }
        guard !pathParameters.isEmpty else {
            return fixedPathExpression(path: path, pathType: pathType, argumentName: argumentName)
        }

        let replacements = pathParameters
            .map { parameter in
                let value = parameter.dataType.kotlinOperationPathSegmentExpression(parameter.propertyName.kotlinPropertyName)
                return ".replace(\("{\(parameter.rawName)}".kotlinStringLiteral), \(value))"
                    .prepad(1) as any Node
            }

        return Block {
            "private fun requestPath(): ApiRequestPath {"
            Indentation {
                "val path ="
                Indentation {
                    path.kotlinStringLiteral
                    NodeList(replacements)
                }
                "return ApiRequestPath.\(pathType)(\(argumentName) = path)"
            }
            "}"
        }
        .toString()
    }

    private func fixedPathExpression(path: String, pathType: String, argumentName: String) -> String {
        let expression = "ApiRequestPath.\(pathType)(\(argumentName) = \(path.kotlinStringLiteral))"
        let declaration = "private fun requestPath(): ApiRequestPath = \(expression)"
        guard declaration.count > 112 else {
            return declaration
        }

        return Block {
            "private fun requestPath(): ApiRequestPath ="
            Indentation {
                "ApiRequestPath.\(pathType)("
                Indentation {
                    "\(argumentName) = \(path.kotlinStringLiteral),"
                }
                ")"
            }
        }
        .toString()
    }

    private func queryParametersFunction() -> String {
        mapFunction(
            name: "queryParameters",
            parameters: operation.expandedParameters.filter { $0.location == .query },
        )
    }

    private func headersFunction() -> String {
        let headers = operation.expandedParameters.filter { $0.location == .header }
        let cookies = operation.expandedParameters.filter { $0.location == .cookie }
        let lastEventId = isResumable ? ["lastEventId?.let { values[\"Last-Event-ID\"] = it }"] : []
        return mapFunction(name: "headers", parameters: headers, additionalLines: cookieHeaderLines(cookies) + lastEventId)
    }

    private func mapFunction(name: String, parameters: [ApiParameter], additionalLines: [String] = []) -> String {
        if parameters.isEmpty, additionalLines.isEmpty {
            return Block {
                "private fun \(name)(): Map<String, String> = emptyMap()"
            }
            .toString()
        }

        let lines = (parameters.map(mapAssignment) + additionalLines).map { $0 as any Node }
        return Block {
            "private fun \(name)(): Map<String, String> {"
            Indentation {
                "val values = mutableMapOf<String, String>()"
                NodeList(lines)
                "return values"
            }
            "}"
        }
        .toString()
    }

    private func mapAssignment(for parameter: ApiParameter) -> String {
        let propertyName = parameter.propertyName.kotlinPropertyName
        let value = parameter.dataType.kotlinOperationFormValueExpression(propertyName)
        let key = parameter.rawName.kotlinStringLiteral
        if isGeneratedApiKeyParameter(parameter) {
            return "\(propertyName)?.takeIf { it.isNotBlank() }?.let { values[\(key)] = \(parameter.dataType.kotlinOperationFormValueExpression("it")) }"
        }

        if parameter.isRequired {
            return "values[\(key)] = \(value)"
        }

        if parameter.dataType.isKotlinOperationCollection {
            let itemValue = parameter.dataType.kotlinOperationFormValueExpression("it")
            return Block {
                "\(propertyName)?.takeIf { it.isNotEmpty() }?.let {"
                Indentation {
                    "values[\(key)] = \(itemValue)"
                }
                "}"
            }
            .toString()
        }

        return "\(propertyName)?.let { values[\(key)] = \(parameter.dataType.kotlinOperationFormValueExpression("it")) }"
    }

    private func isGeneratedApiKeyParameter(_ parameter: ApiParameter) -> Bool {
        guard parameter.location == .header,
              parameter.rawName == "Authorization",
              parameter.propertyName == "apiKey",
              case .string = parameter.dataType else {
            return false
        }
        return true
    }

    private func cookieHeaderLines(_ cookies: [ApiParameter]) -> [String] {
        guard !cookies.isEmpty else {
            return []
        }

        let cookieMap = cookies.map(mapAssignment).joined(separator: "\n")
        return [
            Block {
                "val cookies = mutableMapOf<String, String>()"
                cookieMap.replacingOccurrences(of: "values[", with: "cookies[")
                "cookies.toCookieHeader()?.let { values[\"Cookie\"] = it }"
            }
            .toString()
        ]
    }

    private func normalizedRelativePath(_ path: String) -> String {
        path.starts(with: "/") ? path : "/\(path)"
    }
}

struct KotlinAndroidApiServiceEmitter {
    let definition: ApiService
    let moduleName: String
    let options: KotlinAndroidGeneratorOptions

    init(definition: ApiService, moduleName: String, options: KotlinAndroidGeneratorOptions = .init()) {
        self.definition = definition
        self.moduleName = moduleName
        self.options = options
    }

    func kotlinCode(packageName: String? = nil, imports: [String] = []) -> any Node {
        KotlinAndroidFileEmitter.renderNode(
            packageName: packageName,
            imports: imports,
            body: serviceDeclaration(),
        )
    }

    func serviceDeclaration() -> any Node {
        let pagedResultsOperations = definition.operations.filter {
            KotlinAndroidOperationEmitter(operation: $0, options: options).hasPagedResultsResponse
        }
        let nextPageRequest = pagedResultsOperations.isEmpty ? "" : nextPageRequestDeclaration()
        return Block {
            "interface \(definition.kotlinApiTypeName(moduleName: moduleName)) {"
            Indentation {
                (
                    definition.operations.map {
                        KotlinAndroidOperationEmitter(operation: $0, options: options).serviceMethodDeclaration() as any Node
                    }
                        + pagedResultsOperations.map {
                            KotlinAndroidOperationEmitter(operation: $0, options: options).nextPageMethodDeclaration() as any Node
                        },
                )
                .map { $0.toString() }
                .joined(separator: "\n\n")
            }
            "}"
            NewLine()
            nextPageRequest
            if !nextPageRequest.isEmpty {
                NewLine()
            }
            "class \(definition.kotlinApiServiceTypeName(moduleName: moduleName))("
            Indentation {
                "private val client: RestClient,"
            }
            ") : \(definition.kotlinApiTypeName(moduleName: moduleName)) {"
            Indentation {
                (
                    definition.operations.map {
                        KotlinAndroidOperationEmitter(operation: $0, options: options).serviceMethodImplementation() as any Node
                    }
                        + pagedResultsOperations.map {
                            KotlinAndroidOperationEmitter(operation: $0, options: options).nextPageMethodImplementation()
                        },
                )
                .map { $0.toString() }
                .joined(separator: "\n\n")
            }
            "}"
        }
    }

    private func nextPageRequestDeclaration() -> String {
        Block {
            "private data class NextPageRequest("
            Indentation {
                "val requestUrl: String,"
                "val headers: Map<String, String>,"
            }
            ") : ApiRequestConvertible {"
            Indentation {
                "override fun toApiRequest(): ApiRequest ="
                Indentation {
                    "ApiRequest("
                    Indentation {
                        "method = \"GET\","
                        "path = ApiRequestPath.Runtime(requestUrl = requestUrl),"
                        "headers = headers,"
                        "accept = \"application/json\","
                    }
                    ")"
                }
            }
            "}"
        }
        .toString()
    }
}

struct KotlinAndroidApiAggregateServiceEmitter {
    let modules: [ApiModule]

    func kotlinCode(packageName: String? = nil, imports: [String] = []) -> any Node {
        KotlinAndroidFileEmitter.renderNode(
            packageName: packageName,
            imports: imports,
            body: aggregateDeclaration(),
        )
    }

    func aggregateDeclaration() -> any Node {
        let moduleDeclarations = modules
            .filter { !$0.definitions.isEmpty }
            .map(moduleDeclaration)

        let apiModulesConstructor = modules
            .filter { !$0.definitions.isEmpty }
            .map { "val \($0.kotlinModulePropertyName): \($0.kotlinApiModuleTypeName)," }
            .joined(separator: "\n")

        return Block {
            moduleDeclarations.map { $0.toString() }.joined(separator: "\n\n")
            NewLine()
            "data class ApiModules("
            Indentation {
                apiModulesConstructor
                "val errors: SharedFlow<ApiError> = MutableSharedFlow(),"
            }
            ") {"
            Indentation {
                "constructor(client: RestClient) : this("
                Indentation {
                    modules
                        .filter { !$0.definitions.isEmpty }
                        .map { "\($0.kotlinModulePropertyName) = \($0.kotlinApiModuleTypeName)(client = client)," }
                        .joined(separator: "\n")
                    "errors = client.errors,"
                }
                ")"
            }
            "}"
        }
    }

    private func moduleDeclaration(_ module: ApiModule) -> any Node {
        let properties = module.definitions
            .map { "val \($0.kotlinApiPropertyName): \($0.kotlinApiTypeName(moduleName: module.name))," }
            .joined(separator: "\n")
        let serviceArguments = module.definitions
            .map {
                "\($0.kotlinApiPropertyName) = \($0.kotlinApiServiceTypeName(moduleName: module.name))(client = client),"
            }
            .joined(separator: "\n")

        return Block {
            "data class \(module.kotlinApiModuleTypeName)("
            Indentation {
                properties
            }
            ") {"
            Indentation {
                "constructor(client: RestClient) : this("
                Indentation {
                    serviceArguments
                }
                ")"
            }
            "}"
        }
    }
}

enum KotlinAndroidFileEmitter {
    static func render(packageName: String?, imports: [String], body: any Node) -> String {
        renderNode(packageName: packageName, imports: imports, body: body).toString()
    }

    static func renderNode(packageName: String?, imports: [String], body: any Node) -> any Node {
        var nodes: [any Node] = []
        nodes.append(KotlinAndroidGeneratedTextFile.managedHeader)
        if let packageName {
            nodes.append("package \(packageName)")
            nodes.append(NewLine())
        }
        if !imports.isEmpty {
            nodes.append(contentsOf: sortedImports(imports).map { "import \($0)" as any Node })
            nodes.append(NewLine())
        }
        nodes.append(body)
        return Block {
            NodeList(nodes)
        }
    }

    private static func sortedImports(_ imports: [String]) -> [String] {
        imports.sorted { lhs, rhs in
            let lhsGroup = importGroup(lhs)
            let rhsGroup = importGroup(rhs)
            if lhsGroup != rhsGroup {
                return lhsGroup < rhsGroup
            }
            return lhs < rhs
        }
    }

    private static func importGroup(_ importPath: String) -> Int {
        if importPath.contains(" as ") {
            return 4
        }
        if importPath.hasPrefix("java.") {
            return 1
        }
        if importPath.hasPrefix("javax.") {
            return 2
        }
        if importPath.hasPrefix("kotlin.") {
            return 3
        }
        return 0
    }
}

private extension ApiRequestBody {
    var hasBody: Bool {
        switch self {
            case .none:
                false
            case let .json(type):
                type != nil
            default:
                true
        }
    }

    var isMultipart: Bool {
        switch self {
            case .multiPart:
                true
            default:
                false
        }
    }

    var isFile: Bool {
        switch self {
            case .file:
                true
            default:
                false
        }
    }

    var isBinary: Bool {
        switch self {
            case .binary:
                true
            default:
                false
        }
    }

    var isUpload: Bool {
        isFile || isBinary
    }

    var requiresProgress: Bool {
        isMultipart || isUpload || isBinary
    }

    func bodyTypeExpression(options: KotlinAndroidGeneratorOptions) -> String {
        switch self {
            case let .json(type?):
                "apiBodySerializer<\(type.kotlinTypeDeclaration(mappings: options.typeMappings))>()"
            case .none,
                 .binary,
                 .file,
                 .multiPart,
                 .json(nil):
                "null"
        }
    }
}

private extension Int {
    var isHttpBodylessStatus: Bool {
        (100 ..< 200).contains(self) || self == 204 || self == 205 || self == 304
    }
}

private extension ApiOperation {
    func kotlinOperationImports(mappings: [KotlinTypeMapping]) -> Set<String> {
        let parameterImports = expandedParameters
            .map { $0.dataType.kotlinOperationImports(mappings: mappings) }
            .reduce(Set<String>()) { $0.union($1) }
        let requestImports = request.dataType?.kotlinTypeImports(mappings: mappings) ?? []
        let responseImports = response.dataTypes
            .map { $0.kotlinTypeImports(mappings: mappings) }
            .reduce(Set<String>()) { $0.union($1) }
        let streamImports: Set<String> = response.eventStream.map { stream in
            stream.events.contains { $0.dataType.map { !$0.usesDirectKotlinByteArraySerializer } ?? false }
                ? ["kotlinx.serialization.serializer"] : []
        } ?? []
        return parameterImports
            .union(requestImports)
            .union(responseImports)
            .union(streamImports)
    }
}
