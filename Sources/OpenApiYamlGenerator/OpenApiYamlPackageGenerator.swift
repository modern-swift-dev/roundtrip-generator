import Foundation
import GeneratorBuilder
import GeneratorModels

// swiftlint:disable cyclomatic_complexity

/// Why ``OpenApiYamlPackageGenerator`` can't describe a package.
public enum OpenApiYamlPackageGeneratorError: Error, Equatable, LocalizedError {
    /// A message channel and another operation have the same HTTP method and path. The value names both, such as `GET /users`.
    case duplicateMethodAndPath(String)
    /// Two operations would have the same `operationId`, even with their parts separated. The operations are named like `Shop.Orders.List`.
    case duplicateOperationId(String, first: String, second: String)
    /// Two different types would be the same component of `components/schemas`.
    case duplicateSchemaName(String, first: String, second: String)

    /// A message naming the path, operations or types, and what to change.
    public var errorDescription: String? {
        switch self {
            case let .duplicateMethodAndPath(methodAndPath):
                "A message channel and another operation both have \(methodAndPath), and OpenAPI allows one operation per method and path; change the path of one"
            case let .duplicateOperationId(operationId, first, second):
                "Operations \(first) and \(second) would both have the operationId \(operationId) in OpenAPI; rename one"
            case let .duplicateSchemaName(name, first, second):
                if first == second {
                    "Two different types named \(first) would both be the OpenAPI component \(name); rename one"
                } else {
                    "\(first) and \(second) would both be the OpenAPI component \(name); rename one"
                }
        }
    }
}

/// Generates an OpenAPI 3.2.0 document in YAML for an `ApiPackage`.
///
/// Operations with absolute or runtime paths are left out of `paths`.
public struct OpenApiYamlPackageGenerator {
    /// The package the document describes: the given package without its internal operations and modules.
    public let package: ApiPackage
    /// The generator options.
    public let options: OpenApiYamlGeneratorOptions
    private let contract: ApiPackage

    /// Creates a generator.
    ///
    /// - parameter package: The contract to document. Its internal operations and modules are left out.
    /// - parameter options: The document's title, version, servers and file name.
    public init(package: ApiPackage, options: OpenApiYamlGeneratorOptions = .init()) {
        self.package = package.documentedPackage
        self.options = options
        contract = package
    }

    /// Generates the document and writes it under the package's `targetDirUrl`, replacing a previously generated one.
    ///
    /// - Throws: Whatever ``generatedFile()`` throws, ``OpenApiYamlGeneratedTextFileError`` or a file system error.
    public func write() throws {
        try generatedFile().write(to: package.targetDirUrl)
    }

    /// Validates the package and returns the document without writing it.
    ///
    /// - Throws: ``OpenApiYamlPackageGeneratorError``, or `ApiValidationError` if the package breaks a rule shared by all
    ///   targets, still has operations that belong to API majors, or has public operations or types that refer to types only an
    ///   internal module declares.
    public func generatedFile() throws -> OpenApiYamlGeneratedTextFile {
        OpenApiYamlGeneratedTextFile(relativePath: options.fileName, contents: try render())
    }

    /// Returns ``generatedFile()`` as an array, the same shape as the other generators' `generatedFiles()`.
    ///
    /// - Throws: Whatever ``generatedFile()`` throws.
    public func generatedFiles() throws -> [OpenApiYamlGeneratedTextFile] {
        [try generatedFile()]
    }

    private func render() throws -> String {
        try contract.requireResolvedMajors()
        try contract.validateInternalReferences()
        try package.validateContract()
        try validateUniqueMethodAndPath()
        try validateUniqueOperationIds()
        var context = OpenApiYamlRenderContext()
        registerComponents(in: &context)
        try validateUniqueSchemaNames(context)

        var yaml = OpenApiYamlWriter()
        yaml.line(OpenApiYamlGeneratedTextFile.managedHeader)
        yaml.line("openapi: 3.2.0")
        yaml.map("info") {
            yaml.scalar("title", options.title ?? package.name)
            yaml.scalar("version", options.version)
        }
        if !options.servers.isEmpty {
            yaml.list("servers", values: options.servers) { server in
                yaml.scalar("url", server)
            }
        }
        yaml.map("paths") {
            renderPaths(&yaml, context: context)
        }
        yaml.map("components") {
            let channels = messageChannelOperations()
            if !context.schemas.isEmpty || !channels.isEmpty {
                yaml.map("schemas") {
                    for name in context.schemaOrder {
                        guard let dataType = context.schemas[name] else {
                            continue
                        }
                        renderComponents(name: name, dataType, &yaml, context: &context)
                    }
                    for channel in channels {
                        renderMessageChannelSchemas(channel, &yaml, context: &context)
                    }
                }
            }
            yaml.map("securitySchemes") {
                yaml.map("apiKey") {
                    yaml.scalar("type", "apiKey")
                    yaml.scalar("in", "header")
                    yaml.scalar("name", "Authorization")
                }
            }
        }
        return yaml.output
    }

    /// Every type name is one component, whichever module declares it. Declaring the same schema twice is harmless.
    private func validateUniqueSchemaNames(_ context: OpenApiYamlRenderContext) throws {
        func rendered(_ dataType: ApiTypeSchema, name: String) -> String {
            var yaml = OpenApiYamlWriter()
            var context = context
            renderComponents(name: name, dataType, &yaml, context: &context)
            return yaml.output
        }

        for redeclared in context.redeclaredSchemas {
            let name = redeclared.name
            guard let first = context.schemas[name], rendered(first, name: name) == rendered(redeclared.dataType, name: name) else {
                throw OpenApiYamlPackageGeneratorError.duplicateSchemaName(name, first: context.typeNames[name, default: name], second: redeclared.typeName)
            }
        }
        var owners = context.typeNames
        func claim(_ name: String, for owner: String) throws {
            if let first = owners.updateValue(owner, forKey: name) {
                throw OpenApiYamlPackageGeneratorError.duplicateSchemaName(name, first: first, second: owner)
            }
        }
        for dataType in context.schemaOrder.compactMap({ context.schemas[$0] }) {
            guard case let .dynamicObject(typeName, _, _, _, variants, _, _, _, _) = dataType else {
                continue
            }
            for (variant, name) in zip(variants, context.variantSchemaNames(of: dataType)) {
                try claim(name, for: "Variant \(variant.objectTypeName) of \(typeName)")
            }
        }
        for item in messageChannelOperations() {
            guard let channel = item.operation.response.messageChannel else {
                continue
            }
            for (direction, messages) in [(ApiChannelDirection.client, channel.clientMessages), (.server, channel.serverMessages)] {
                try claim(context.channelSchemaName(item, direction: direction), for: "The \(direction.rawValue) messages of \(item.name)")
                for message in messages {
                    try claim(
                        context.channelMessageSchemaName(item, direction: direction, message: message),
                        for: "The \(direction.rawValue) message \(message.propertyName) of \(item.name)",
                    )
                }
            }
        }
    }

    /// Emits a type's component and, for a dynamic object, one component per variant.
    private func renderComponents(name: String, _ dataType: ApiTypeSchema, _ yaml: inout OpenApiYamlWriter, context: inout OpenApiYamlRenderContext) {
        yaml.map(OpenApiYamlWriter.quote(name)) {
            if case let .genericReference(typeName, genericTypes) = dataType {
                yaml.scalar("type", "object")
                if let runtimeType = OpenApiYamlRuntimeType(typeName: typeName, genericTypes: genericTypes) {
                    renderRuntimeType(runtimeType, &yaml, context: &context)
                }
            } else if case let .object(_, properties, _, _, _, _) = dataType, context.patchBodyNames.contains(name) {
                renderObjectSchema(properties: properties, withDefaults: false, &yaml, context: &context)
            } else {
                renderSchema(dataType, &yaml, context: &context)
            }
        }
        guard case let .dynamicObject(_, typePropertyName, dataPropertyName, _, variants, _, _, _, extraProperties) = dataType else {
            return
        }
        for (variant, variantName) in zip(variants, context.variantSchemaNames(of: dataType)) {
            yaml.map(OpenApiYamlWriter.quote(variantName)) {
                let isMerged = dataPropertyName == "__self__"
                func renderEnvelope() {
                    yaml.scalar("type", "object")
                    yaml.map("properties") {
                        yaml.map(OpenApiYamlWriter.quote(typePropertyName)) {
                            yaml.scalar("type", "string")
                            yaml.scalar("const", variant.objectTypeRawName)
                        }
                        if !isMerged {
                            yaml.map(OpenApiYamlWriter.quote(dataPropertyName)) {
                                renderSchema(variant.objectType, &yaml, context: &context)
                            }
                        }
                        renderProperties(extraProperties, &yaml, context: &context)
                    }
                    yaml.list("required", scalars: [typePropertyName] + (isMerged ? [] : [dataPropertyName]) + requiredNames(extraProperties))
                }
                if isMerged {
                    yaml.list("allOf") {
                        yaml.mapItem {
                            renderSchema(variant.objectType, &yaml, context: &context)
                        }
                        yaml.mapItem {
                            renderEnvelope()
                        }
                    }
                } else {
                    renderEnvelope()
                }
            }
        }
    }

    /// Emits the properties that the generated servers give a type of their runtime.
    private func renderRuntimeType(_ type: OpenApiYamlRuntimeType, _ yaml: inout OpenApiYamlWriter, context: inout OpenApiYamlRenderContext) {
        switch type {
            case let .pagedResults(item):
                yaml.map("properties") {
                    yaml.map("results") {
                        renderSchema(.array(item), &yaml, context: &context)
                    }
                    yaml.map("next") {
                        renderNullableSchema(.string(), &yaml, context: &context)
                    }
                    yaml.map("count") {
                        yaml.list("anyOf") {
                            yaml.mapItem {
                                yaml.scalar("type", "integer")
                                yaml.scalar("minimum", 0)
                            }
                            yaml.mapItem {
                                yaml.scalar("type", "null")
                            }
                        }
                    }
                }
                yaml.list("required", scalars: ["results"])
            case let .localizedData(value):
                yaml.map("properties") {
                    yaml.map("values") {
                        renderSchema(.keyedByString(value), &yaml, context: &context)
                    }
                }
                yaml.list("required", scalars: ["values"])
        }
    }

    private func messageChannelOperations() -> [OpenApiYamlOperation] {
        let grouped = groupedOperations()
        return grouped.keys.sorted()
            .flatMap { grouped[$0] ?? [] }
            .filter { $0.operation.response.messageChannel != nil }
    }

    /// Emits one `oneOf` per direction, discriminated on `type`, followed by one envelope per message.
    private func renderMessageChannelSchemas(_ item: OpenApiYamlOperation, _ yaml: inout OpenApiYamlWriter, context: inout OpenApiYamlRenderContext) {
        guard let channel = item.operation.response.messageChannel else {
            return
        }
        for (direction, messages) in [(ApiChannelDirection.client, channel.clientMessages), (.server, channel.serverMessages)] {
            let envelopes = messages.map { message in
                (message, context.channelMessageSchemaName(item, direction: direction, message: message))
            }
            yaml.map(OpenApiYamlWriter.quote(context.channelSchemaName(item, direction: direction))) {
                yaml.list("oneOf") {
                    for (_, envelope) in envelopes {
                        yaml.mapItem {
                            yaml.scalar("$ref", "#/components/schemas/\(envelope)")
                        }
                    }
                }
                yaml.map("discriminator") {
                    yaml.scalar("propertyName", "type")
                    yaml.map("mapping") {
                        for (message, envelope) in envelopes {
                            yaml.scalar(OpenApiYamlWriter.quote(message.rawName), "#/components/schemas/\(envelope)")
                        }
                    }
                }
            }
            for (message, envelope) in envelopes {
                yaml.map(OpenApiYamlWriter.quote(envelope)) {
                    yaml.scalar("type", "object")
                    yaml.map("properties") {
                        yaml.map("type") {
                            yaml.scalar("type", "string")
                            yaml.scalar("const", message.rawName)
                        }
                        if let dataType = message.dataType {
                            yaml.map("data") {
                                renderSchema(dataType, &yaml, context: &context)
                            }
                        }
                    }
                    yaml.list("required", scalars: message.dataType == nil ? ["type"] : ["type", "data"])
                }
            }
        }
    }

    private func validateUniqueMethodAndPath() throws {
        for (path, operations) in groupedOperations() {
            let duplicateMethods = Dictionary(grouping: operations, by: { $0.operation.method })
                .first { $0.value.count > 1 }
            if let duplicateMethods {
                throw OpenApiYamlPackageGeneratorError.duplicateMethodAndPath(
                    "\(duplicateMethods.key.httpMethod) \(path)"
                )
            }
        }
    }

    private func validateUniqueOperationIds() throws {
        var names: [String: String] = [:]
        for item in groupedOperations().sorted(by: { $0.key < $1.key }).flatMap(\.value) {
            if let first = names.updateValue(item.name, forKey: item.operationId) {
                throw OpenApiYamlPackageGeneratorError.duplicateOperationId(item.operationId, first: first, second: item.name)
            }
        }
    }

    private func renderPaths(_ yaml: inout OpenApiYamlWriter, context: OpenApiYamlRenderContext) {
        let grouped = groupedOperations()
        for path in grouped.keys.sorted() {
            guard let operations = grouped[path] else {
                continue
            }
            yaml.map(OpenApiYamlWriter.quote(path)) {
                for item in operations.sorted(by: { $0.operation.name < $1.operation.name }) {
                    yaml.map(item.operation.method.rawValue) {
                        renderOperation(item, &yaml, context: context)
                    }
                }
            }
        }
    }

    private func renderOperation(_ item: OpenApiYamlOperation, _ yaml: inout OpenApiYamlWriter, context: OpenApiYamlRenderContext) {
        let operation = item.operation
        yaml.scalar("operationId", item.operationId)
        yaml.scalar("summary", operation.name.capitalCased)
        yaml.list("tags", scalars: [item.tag])
        if operation.path.isRuntime {
            yaml.scalar("x-runtime-url", true)
        }
        if operation.response.messageChannel != nil {
            yaml.map("x-websocket") {
                yaml.map("clientMessages") {
                    yaml.scalar("$ref", "#/components/schemas/\(context.channelSchemaName(item, direction: .client))")
                }
                yaml.map("serverMessages") {
                    yaml.scalar("$ref", "#/components/schemas/\(context.channelSchemaName(item, direction: .server))")
                }
            }
        }
        switch operation.security {
            case .secured:
                yaml.list("security") {
                    yaml.mapItem {
                        yaml.list("apiKey", scalars: [])
                    }
                }
            case .optional:
                yaml.list("security") {
                    yaml.mapItem {
                        yaml.list("apiKey", scalars: [])
                    }
                    yaml.mapItem {}
                }
            case .unsecured:
                yaml.list("security") {
                    yaml.mapItem {}
                }
        }

        // Without the API key of `expandedParameters`, which is a security scheme: OpenAPI ignores a parameter for it.
        let parameters = operation.parameters
        let isResumable = operation.response.eventStream?.resumable == true
        if !parameters.isEmpty || operation.path.isRuntime || isResumable {
            yaml.list("parameters") {
                if operation.path.isRuntime {
                    yaml.mapItem {
                        yaml.scalar("name", "runtimeUrl")
                        yaml.scalar("in", "path")
                        yaml.scalar("required", true)
                        yaml.map("schema") {
                            yaml.scalar("type", "string")
                            yaml.scalar("format", "uri")
                        }
                    }
                }
                for parameter in parameters {
                    yaml.mapItem {
                        renderParameter(parameter, name: item.documentedName(of: parameter), &yaml, context: context)
                    }
                }
                if isResumable {
                    yaml.mapItem {
                        yaml.scalar("name", "Last-Event-ID")
                        yaml.scalar("in", "header")
                        yaml.scalar("required", false)
                        yaml.map("schema") {
                            yaml.scalar("type", "string")
                        }
                    }
                }
            }
        }

        renderRequestBody(
            operation.request,
            method: operation.method,
            repeatedMultipartParts: operation.repeatedMultipartParts,
            optionalMultipartParts: operation.optionalMultipartParts,
            textMultipartParts: operation.textMultipartParts,
            maxMultipartParts: operation.maxMultipartParts,
            &yaml,
            context: context,
        )
        yaml.map("responses") {
            for status in operation.acceptableStatuses.sorted() {
                yaml.map(OpenApiYamlWriter.quote("\(status)")) {
                    yaml.scalar("description", OpenApiYamlStatusDescription.description(forStatus: status))
                    let success = operation.successResponses.first { $0.status == status }
                    if let success, !success.requiredHeaders.isEmpty {
                        yaml.map("headers") {
                            for header in success.requiredHeaders {
                                yaml.map(OpenApiYamlWriter.quote(header)) {
                                    yaml.scalar("required", true)
                                    yaml.map("schema") {
                                        yaml.scalar("type", "string")
                                    }
                                }
                            }
                        }
                    }
                    if status.canCarryResponseBody {
                        renderResponseContent(success?.response ?? operation.response, &yaml, context: context)
                    }
                }
            }
            for error in operation.publicErrors.sorted(by: { $0.status < $1.status }) {
                yaml.map(OpenApiYamlWriter.quote("\(error.status)")) {
                    yaml.scalar("description", OpenApiYamlStatusDescription.description(forStatus: error.status))
                    if error.status.canCarryResponseBody {
                        renderResponseContent(error.response, &yaml, context: context)
                    }
                }
            }
        }
    }

    private func renderParameter(_ parameter: ApiParameter, name: String, _ yaml: inout OpenApiYamlWriter, context: OpenApiYamlRenderContext) {
        yaml.scalar("name", name)
        yaml.scalar("in", parameter.location.rawValue)
        yaml.scalar("required", parameter.location == .path ? true : parameter.isRequired)
        // Generated clients and servers carry an array as one comma-separated value, which
        // OpenAPI's default `form` style for query and cookie parameters would explode.
        if parameter.dataType.isArray, parameter.location == .query || parameter.location == .cookie {
            yaml.scalar("style", "form")
            yaml.scalar("explode", false)
        }
        yaml.map("schema") {
            renderParameterSchema(parameter.dataType, &yaml, context: context)
        }
    }

    private func renderRequestBody(
        _ request: ApiRequestBody,
        method: HttpMethod,
        repeatedMultipartParts: Set<String>,
        optionalMultipartParts: Set<String>,
        textMultipartParts: Set<String>,
        maxMultipartParts: [String: Int],
        _ yaml: inout OpenApiYamlWriter,
        context: OpenApiYamlRenderContext,
    ) {
        switch request {
            case .none:
                return
            case let .binary(mimeType):
                yaml.map("requestBody") {
                    yaml.scalar("required", true)
                    yaml.map("content") {
                        yaml.map(OpenApiYamlWriter.quote(mimeType)) {
                            yaml.map("schema") {
                                yaml.scalar("type", "string")
                                yaml.scalar("format", "binary")
                            }
                        }
                    }
                }
            case .file:
                yaml.map("requestBody") {
                    yaml.scalar("required", true)
                    yaml.map("content") {
                        yaml.map(OpenApiYamlWriter.quote("*/*")) {
                            yaml.map("schema") {
                                yaml.scalar("type", "string")
                                yaml.scalar("format", "binary")
                            }
                        }
                    }
                }
            case let .multiPart(parts):
                yaml.map("requestBody") {
                    yaml.scalar("required", true)
                    yaml.map("content") {
                        yaml.map("multipart/form-data") {
                            yaml.map("schema") {
                                yaml.scalar("type", "object")
                                yaml.map("properties") {
                                    for part in parts {
                                        yaml.map(OpenApiYamlWriter.quote(part)) {
                                            if repeatedMultipartParts.contains(part) {
                                                yaml.scalar("type", "array")
                                                if let maxItems = maxMultipartParts[part] {
                                                    yaml.scalar("maxItems", maxItems)
                                                }
                                                yaml.map("items") {
                                                    yaml.scalar("type", "string")
                                                    if !textMultipartParts.contains(part) {
                                                        yaml.scalar("format", "binary")
                                                    }
                                                }
                                            } else {
                                                yaml.scalar("type", "string")
                                                if !textMultipartParts.contains(part) {
                                                    yaml.scalar("format", "binary")
                                                }
                                            }
                                        }
                                    }
                                }
                                let requiredParts = parts.filter { !optionalMultipartParts.contains($0) }
                                if !requiredParts.isEmpty {
                                    yaml.list("required", scalars: requiredParts)
                                }
                            }
                        }
                    }
                }
            case let .json(dataType):
                guard let dataType else {
                    return
                }
                var mutableContext = context
                yaml.map("requestBody") {
                    yaml.scalar("required", true)
                    yaml.map("content") {
                        yaml.map("application/json") {
                            yaml.map("schema") {
                                if method == .patch, case let .object(_, properties, _, _, _, _) = dataType {
                                    renderObjectSchema(properties: properties, withDefaults: false, &yaml, context: &mutableContext)
                                } else {
                                    renderSchema(dataType, &yaml, context: &mutableContext)
                                }
                            }
                        }
                    }
                }
        }
    }

    private func renderResponseContent(_ response: ApiResponseBody, _ yaml: inout OpenApiYamlWriter, context: OpenApiYamlRenderContext) {
        switch response {
            case .none:
                return
            case let .binary(mimeType):
                yaml.map("content") {
                    yaml.map(OpenApiYamlWriter.quote(mimeType)) {
                        yaml.map("schema") {
                            yaml.scalar("type", "string")
                            yaml.scalar("format", "binary")
                        }
                    }
                }
            case let .eventStream(stream):
                var mutableContext = context
                yaml.map("content") {
                    yaml.map("text/event-stream") {
                        yaml.map("itemSchema") {
                            renderStreamEvents(stream, &yaml, context: &mutableContext)
                        }
                    }
                }
            case .messageChannel:
                // A `101 Switching Protocols` response carries no content; the channel is documented as `x-websocket`.
                return
            case let .json(dataType):
                guard let dataType else {
                    return
                }
                var mutableContext = context
                yaml.map("content") {
                    yaml.map("application/json") {
                        yaml.map("schema") {
                            renderSchema(dataType, &yaml, context: &mutableContext)
                        }
                    }
                }
        }
    }

    private func renderStreamEvents(_ stream: ApiEventStream, _ yaml: inout OpenApiYamlWriter, context: inout OpenApiYamlRenderContext) {
        yaml.list("oneOf") {
            for event in stream.events {
                yaml.mapItem {
                    yaml.scalar("title", event.rawName)
                    yaml.scalar("type", "object")
                    yaml.map("properties") {
                        yaml.map("event") {
                            yaml.scalar("type", "string")
                            yaml.scalar("const", event.rawName)
                        }
                        if let dataType = event.dataType {
                            yaml.map("data") {
                                yaml.scalar("type", "string")
                                yaml.scalar("contentMediaType", "application/json")
                                yaml.map("contentSchema") {
                                    renderSchema(dataType, &yaml, context: &context)
                                }
                            }
                        }
                        if stream.resumable {
                            yaml.map("id") {
                                yaml.scalar("type", "string")
                            }
                        }
                    }
                    yaml.list("required", scalars: event.dataType == nil ? ["event"] : ["event", "data"])
                }
            }
        }
    }

    /// Emits a type without its default value, which belongs to the property that has the type: in a patch the same type
    /// has no default, because a field left out stays as it is.
    private func renderSchema(_ dataType: ApiTypeSchema, _ yaml: inout OpenApiYamlWriter, context: inout OpenApiYamlRenderContext) {
        if let valueType = dataType.openApiPatchableValueType {
            // An omitted property leaves the value alone, and an explicit null clears it.
            renderNullableSchema(valueType, &yaml, context: &context)
            return
        }
        switch dataType {
            case .uuid:
                yaml.scalar("type", "string")
                yaml.scalar("format", "uuid")
            case .string:
                yaml.scalar("type", "string")
            case .int:
                renderInteger(Int.self, &yaml)
            case .int64:
                renderInteger(Int64.self, &yaml)
            case .int32:
                renderInteger(Int32.self, &yaml)
            case .int16:
                renderInteger(Int16.self, &yaml)
            case .int8:
                renderInteger(Int8.self, &yaml)
            case .uint:
                renderInteger(UInt.self, &yaml)
            case .uint64:
                renderInteger(UInt64.self, &yaml)
            case .uint32:
                renderInteger(UInt32.self, &yaml)
            case .uint16:
                renderInteger(UInt16.self, &yaml)
            case .uint8:
                renderInteger(UInt8.self, &yaml)
            case .double:
                yaml.scalar("type", "number")
                yaml.scalar("format", "double")
            case .date:
                yaml.scalar("type", "string")
                yaml.scalar("format", "date-time")
            case .timelessDate:
                yaml.scalar("type", "string")
                yaml.scalar("format", "date")
            case .time:
                yaml.scalar("type", "string")
                yaml.scalar("format", "time-local")
            case .url:
                yaml.scalar("type", "string")
                yaml.scalar("format", "uri")
            case .bool:
                yaml.scalar("type", "boolean")
            case .binary:
                // Bytes inside JSON are a base64 string, unlike a whole binary body or multipart part.
                yaml.scalar("type", "string")
                yaml.scalar("contentEncoding", "base64")
            case let .keyedByString(type, isOptional):
                yaml.scalar("type", "object")
                yaml.map("additionalProperties") {
                    if isOptional {
                        renderNullableSchema(type, &yaml, context: &context)
                    } else {
                        renderSchema(type, &yaml, context: &context)
                    }
                }
            case let .stringEnum(_, values, _, _, supportGarbage):
                yaml.scalar("type", "string")
                yaml.list("enum", scalars: values.map(\.rawName))
                if supportGarbage {
                    yaml.scalar("x-supports-unknown-values", true)
                }
            case let .intEnum(_, values, _, _):
                yaml.scalar("type", "integer")
                yaml.list("enum", scalars: values.map(\.rawValue))
            case let .array(type):
                yaml.scalar("type", "array")
                yaml.map("items") {
                    renderSchema(type, &yaml, context: &context)
                }
            case let .object(_, properties, _, _, _, _):
                renderObjectSchema(properties: properties, &yaml, context: &context)
            case let .dynamicObject(_, typePropertyName, _, _, variants, supportGarbage, _, _, _):
                let references = context.variantSchemaNames(of: dataType).map { "#/components/schemas/\($0)" }
                yaml.list("oneOf") {
                    for reference in references {
                        yaml.mapItem {
                            yaml.scalar("$ref", reference)
                        }
                    }
                }
                yaml.map("discriminator") {
                    yaml.scalar("propertyName", typePropertyName)
                    yaml.map("mapping") {
                        for (variant, reference) in zip(variants, references) {
                            yaml.scalar(OpenApiYamlWriter.quote(variant.objectTypeRawName), reference)
                        }
                    }
                }
                if supportGarbage {
                    yaml.scalar("x-supports-unknown-values", true)
                }
            case let .reference(typeName, _, _, _, dataType):
                if let dataType {
                    context.register(dataType)
                }
                yaml.scalar("$ref", "#/components/schemas/\(context.schemaName(for: typeName))")
            case let .genericReference(typeName, genericTypes):
                let name = context.genericSchemaName(typeName: typeName, genericTypes: genericTypes)
                yaml.scalar("$ref", "#/components/schemas/\(name)")
        }
    }

    /// - Parameter withDefaults: `false` for the body of a `PATCH`, where a property left out stays as it is.
    private func renderObjectSchema(properties: [ApiModelProperty], withDefaults: Bool = true, _ yaml: inout OpenApiYamlWriter, context: inout OpenApiYamlRenderContext) {
        yaml.scalar("type", "object")
        if properties.contains(where: \.publishedAsField) {
            yaml.map("properties") {
                renderProperties(properties, withDefaults: withDefaults, &yaml, context: &context)
            }
            let required = requiredNames(properties)
            if !required.isEmpty {
                yaml.list("required", scalars: required)
            }
        }
    }

    private func renderProperties(_ properties: [ApiModelProperty], withDefaults: Bool = true, _ yaml: inout OpenApiYamlWriter, context: inout OpenApiYamlRenderContext) {
        for property in properties where property.publishedAsField {
            let enumeration: [Bool]? = if case let .booleanLiteral(value) = property.constraint {
                [value]
            } else {
                nil
            }
            // An omitted property of a patch leaves the value alone, and an explicit null clears it.
            let patchedType = property.dataType.openApiPatchableValueType
            let acceptsNull = patchedType == nil ? property.presence == .optionalNullable : property.patchAcceptsNull
            let dataType = patchedType ?? property.dataType
            yaml.map(OpenApiYamlWriter.quote(property.rawName)) {
                if acceptsNull {
                    renderNullableSchema(dataType, enumeration: enumeration, &yaml, context: &context)
                } else {
                    renderSchema(dataType, &yaml, context: &context)
                    if let enumeration {
                        yaml.list("enum", scalars: enumeration)
                    }
                }
                if withDefaults {
                    renderDefault(of: property, &yaml, context: context)
                }
            }
        }
    }

    private func renderDefault(of property: ApiModelProperty, _ yaml: inout OpenApiYamlWriter, context: OpenApiYamlRenderContext) {
        switch context.declaration(of: property.dataType) {
            case let .string(value?):
                yaml.scalar("default", value)
            case let .int(value?):
                yaml.scalar("default", value)
            case let .int64(value?):
                yaml.scalar("default", value)
            case let .int32(value?):
                yaml.scalar("default", value)
            case let .int16(value?):
                yaml.scalar("default", value)
            case let .int8(value?):
                yaml.scalar("default", value)
            case let .uint(value?):
                yaml.scalar("default", value)
            case let .uint64(value?):
                yaml.scalar("default", value)
            case let .uint32(value?):
                yaml.scalar("default", value)
            case let .uint16(value?):
                yaml.scalar("default", value)
            case let .uint8(value?):
                yaml.scalar("default", value)
            case let .double(value?):
                yaml.scalar("default", value)
            case let .url(value?):
                yaml.scalar("default", value.absoluteString)
            case let .bool(value):
                if case let .booleanLiteral(literal) = property.constraint, literal != value {
                    return
                }
                yaml.scalar("default", value)
            case let .stringEnum(_, values, initialValue?, _, _):
                // The contract names the case; JSON carries its raw value.
                if let value = values.first(where: { $0.name == initialValue }) {
                    yaml.scalar("default", value.rawName)
                }
            case let .intEnum(_, _, initialValue?, _):
                yaml.scalar("default", initialValue)
            default:
                return
        }
    }

    private func requiredNames(_ properties: [ApiModelProperty]) -> [String] {
        properties
            .filter { $0.publishedAsField && $0.required && $0.dataType.openApiPatchableValueType == nil }
            .map(\.rawName)
    }

    private func renderNullableSchema(
        _ dataType: ApiTypeSchema,
        enumeration: [Bool]? = nil,
        _ yaml: inout OpenApiYamlWriter,
        context: inout OpenApiYamlRenderContext,
    ) {
        yaml.list("anyOf") {
            yaml.mapItem {
                renderSchema(dataType, &yaml, context: &context)
                if let enumeration {
                    yaml.list("enum", scalars: enumeration)
                }
            }
            yaml.mapItem {
                yaml.scalar("type", "null")
            }
        }
    }

    private func renderParameterSchema(_ dataType: ApiParameter.DataType, _ yaml: inout OpenApiYamlWriter, context: OpenApiYamlRenderContext) {
        var mutableContext = context
        switch dataType {
            case let .bool(value):
                yaml.scalar("type", "boolean")
                if let value {
                    yaml.scalar("default", value)
                }
            case let .boolArray(values):
                renderArrayParameter(itemsType: "boolean", defaultValues: values, &yaml)
            case let .string(value):
                yaml.scalar("type", "string")
                if let value {
                    yaml.scalar("default", value)
                }
            case let .stringArray(values):
                renderArrayParameter(itemsType: "string", defaultValues: values, &yaml)
            case let .int(value):
                renderIntegerParameter(value, &yaml)
            case let .intArray(values):
                renderIntegerArrayParameter(values, &yaml)
            case let .int16(value):
                renderIntegerParameter(value, &yaml)
            case let .int16Array(values):
                renderIntegerArrayParameter(values, &yaml)
            case let .int32(value):
                renderIntegerParameter(value, &yaml)
            case let .int32Array(values):
                renderIntegerArrayParameter(values, &yaml)
            case let .int64(value):
                renderIntegerParameter(value, &yaml)
            case let .int64Array(values):
                renderIntegerArrayParameter(values, &yaml)
            case let .uint(value):
                renderIntegerParameter(value, &yaml)
            case let .uintArray(values):
                renderIntegerArrayParameter(values, &yaml)
            case let .uint16(value):
                renderIntegerParameter(value, &yaml)
            case let .uint16Array(values):
                renderIntegerArrayParameter(values, &yaml)
            case let .uint32(value):
                renderIntegerParameter(value, &yaml)
            case let .uint32Array(values):
                renderIntegerArrayParameter(values, &yaml)
            case let .uint64(value):
                renderIntegerParameter(value, &yaml)
            case let .uint64Array(values):
                renderIntegerArrayParameter(values, &yaml)
            case let .stringEnumValue(type, defaultValue):
                renderSchema(type, &yaml, context: &mutableContext)
                if let defaultValue {
                    yaml.scalar("default", defaultValue)
                }
            case let .stringEnumArray(type, defaultValues):
                yaml.scalar("type", "array")
                yaml.map("items") {
                    renderSchema(type, &yaml, context: &mutableContext)
                }
                if let defaultValues {
                    yaml.list("default", scalars: defaultValues)
                }
            case let .intEnumValue(type, defaultValue):
                renderSchema(type, &yaml, context: &mutableContext)
                if let defaultValue {
                    yaml.scalar("default", defaultValue)
                }
            case let .intEnumArray(type, defaultValues):
                yaml.scalar("type", "array")
                yaml.map("items") {
                    renderSchema(type, &yaml, context: &mutableContext)
                }
                if let defaultValues {
                    yaml.list("default", scalars: defaultValues)
                }
            case .dateTime:
                yaml.scalar("type", "string")
                yaml.scalar("format", "date-time")
            case .date:
                yaml.scalar("type", "string")
                yaml.scalar("format", "date")
            case .time:
                yaml.scalar("type", "string")
                yaml.scalar("format", "time-local")
        }
    }

    private func renderArrayParameter(itemsType: String, defaultValues: [some Any]?, _ yaml: inout OpenApiYamlWriter) {
        yaml.scalar("type", "array")
        yaml.map("items") {
            yaml.scalar("type", itemsType)
        }
        if let defaultValues {
            yaml.list("default", scalars: defaultValues)
        }
    }

    private func renderIntegerParameter<Value: FixedWidthInteger>(_ value: Value?, _ yaml: inout OpenApiYamlWriter) {
        renderInteger(Value.self, &yaml)
        if let value {
            yaml.scalar("default", value)
        }
    }

    private func renderIntegerArrayParameter<Value: FixedWidthInteger>(_ values: [Value]?, _ yaml: inout OpenApiYamlWriter) {
        yaml.scalar("type", "array")
        yaml.map("items") {
            renderInteger(Value.self, &yaml)
        }
        if let values {
            yaml.list("default", scalars: values)
        }
    }

    /// Emits the type, its format in the OpenAPI Format Registry, and its range. The bounds of 64-bit integers are left to
    /// the format, because many JSON readers cannot represent them.
    private func renderInteger<Value: FixedWidthInteger>(_: Value.Type, _ yaml: inout OpenApiYamlWriter) {
        yaml.scalar("type", "integer")
        yaml.scalar("format", "\(Value.isSigned ? "int" : "uint")\(Value.bitWidth)")
        if Value.bitWidth < 64 {
            yaml.scalar("minimum", Value.min)
            yaml.scalar("maximum", Value.max)
        } else if !Value.isSigned {
            yaml.scalar("minimum", 0)
        }
    }

    /// The operations of each path item. OpenAPI forbids two paths that only name their placeholders differently, so the
    /// first operation's path stands for all of them.
    private func groupedOperations() -> [String: [OpenApiYamlOperation]] {
        var result: [String: [OpenApiYamlOperation]] = [:]
        var documentedPaths: [String: ApiRoutePath] = [:]
        for module in package.modules {
            for definition in module.definitions {
                for operation in definition.operations {
                    guard case let .relative(relativePath) = operation.path else {
                        continue
                    }
                    let path = ApiRoutePath(relativePath)
                    let route = path.route + (path.endsWithSlash ? "/" : "")
                    let documentedPath = documentedPaths[route, default: path]
                    documentedPaths[route] = documentedPath
                    let item = OpenApiYamlOperation(
                        moduleName: module.name,
                        definitionName: definition.name,
                        operation: operation,
                        pathParameterNames: Dictionary(uniqueKeysWithValues: zip(path.placeholderNames, documentedPath.placeholderNames)),
                    )
                    result[documentedPath.encoded, default: []].append(item)
                }
            }
        }
        // The parts of an id are separated only where two operations would share it, so other ids stay as they are.
        let duplicates = Dictionary(grouping: result.values.joined().map(\.operationId), by: \.self).filter { $0.value.count > 1 }
        return result.mapValues { operations in
            operations.map { item in
                var item = item
                item.separatesNames = duplicates[item.operationId] != nil
                return item
            }
        }
    }

    private func registerComponents(in context: inout OpenApiYamlRenderContext) {
        for dataType in package.commonReferences + package.references {
            context.register(dataType)
        }
        for module in package.referencedModules + package.modules {
            for dataType in module.references {
                context.register(dataType)
            }
            for definition in module.definitions {
                for dataType in definition.referencedTypes {
                    context.register(dataType)
                }
                for operation in definition.operations {
                    if let requestType = operation.request.dataType {
                        context.registerUsed(type: requestType)
                        if operation.method == .patch {
                            context.registerPatchBody(requestType)
                        }
                    }
                    for responseType in operation.response.dataTypes {
                        context.registerUsed(type: responseType)
                    }
                    for success in operation.successResponses {
                        if let responseType = success.response.dataType {
                            context.registerUsed(type: responseType)
                        }
                    }
                    for error in operation.publicErrors {
                        if let responseType = error.response.dataType {
                            context.registerUsed(type: responseType)
                        }
                    }
                    for parameter in operation.expandedParameters {
                        context.registerUsed(parameterType: parameter.dataType)
                    }
                }
            }
        }
    }
}

private struct OpenApiYamlRenderContext {
    private(set) var schemas: [String: ApiTypeSchema] = [:]
    private(set) var schemaOrder: [String] = []
    /// The name in the contract of the type that each component describes.
    private(set) var typeNames: [String: String] = [:]
    /// Types declared under a component name that another type already has.
    private(set) var redeclaredSchemas: [(name: String, typeName: String, dataType: ApiTypeSchema)] = []
    /// The components that are the body of a `PATCH`.
    private(set) var patchBodyNames: Set<String> = []
    /// Names that are only referenced so far, without a declaration.
    private var placeholderNames: Set<String> = []
    private var visitedTypeIDs: Set<UUID> = []

    mutating func register(_ dataType: ApiTypeSchema) {
        if let valueType = dataType.openApiPatchableValueType {
            registerUsed(type: valueType)
            return
        }
        switch dataType {
            case .reference,
                 .genericReference:
                registerUsed(type: dataType)
            default:
                if declaredSchemaName(for: dataType) != nil, let typeName = dataType.typeName {
                    register(dataType, typeName: typeName)
                } else {
                    registerNested(in: dataType)
                }
        }
    }

    mutating func registerUsed(type dataType: ApiTypeSchema) {
        if let valueType = dataType.openApiPatchableValueType {
            registerUsed(type: valueType)
            return
        }
        switch dataType {
            case let .reference(typeName, _, _, _, nested):
                if let nested {
                    register(nested, typeName: typeName)
                } else {
                    registerPlaceholder(typeName: typeName)
                }
            case let .genericReference(typeName, genericTypes):
                register(dataType, name: genericSchemaName(typeName: typeName, genericTypes: genericTypes), typeName: dataType.typeName ?? typeName)
            case let .array(type):
                registerUsed(type: type)
            case let .keyedByString(type, _):
                registerUsed(type: type)
            default:
                register(dataType)
        }
    }

    mutating func registerPatchBody(_ dataType: ApiTypeSchema) {
        if let name = declaredSchemaName(for: dataType) {
            patchBodyNames.insert(name)
        }
    }

    mutating func registerUsed(parameterType: ApiParameter.DataType) {
        switch parameterType {
            case let .stringEnumValue(type, _),
                 let .stringEnumArray(type, _),
                 let .intEnumValue(type, _),
                 let .intEnumArray(type, _):
                registerUsed(type: type)
            default:
                return
        }
    }

    func schemaName(for typeName: String) -> String {
        OpenApiYamlRenderContext.sanitizedSchemaName(typeName)
    }

    func genericSchemaName(typeName: String, genericTypes: [ApiTypeSchema]) -> String {
        schemaName(for: typeName + genericTypes.map(genericArgumentName).joined())
    }

    /// What a type is called in the name of a generic type's component.
    private func genericArgumentName(for dataType: ApiTypeSchema) -> String {
        switch dataType {
            case .uuid: "Uuid"
            case .string: "String"
            case .int: "Int"
            case .int64: "Int64"
            case .int32: "Int32"
            case .int16: "Int16"
            case .int8: "Int8"
            case .uint: "Uint"
            case .uint64: "Uint64"
            case .uint32: "Uint32"
            case .uint16: "Uint16"
            case .uint8: "Uint8"
            case .double: "Double"
            case .date: "DateTime"
            case .timelessDate: "Date"
            case .time: "Time"
            case .url: "Url"
            case .bool: "Bool"
            case .binary: "Binary"
            case let .array(type): "\(genericArgumentName(for: type))List"
            case let .keyedByString(type, isOptional): "\(isOptional ? "Nullable" : "")\(genericArgumentName(for: type))Map"
            case let .genericReference(typeName, genericTypes): genericSchemaName(typeName: typeName, genericTypes: genericTypes)
            case let .object(typeName, _, _, _, _, _),
                 let .stringEnum(typeName, _, _, _, _),
                 let .intEnum(typeName, _, _, _),
                 let .dynamicObject(typeName, _, _, _, _, _, _, _, _),
                 let .reference(typeName, _, _, _, _): schemaName(for: typeName)
        }
    }

    /// The component of each variant of a dynamic object, in order. Other types have none.
    func variantSchemaNames(of dataType: ApiTypeSchema) -> [String] {
        guard case let .dynamicObject(typeName, _, _, _, variants, _, _, _, _) = dataType else {
            return []
        }
        return variants.map { schemaName(for: "\(typeName)\($0.objectTypeName.capitalCased)Variant") }
    }

    /// The `oneOf` component that lists every message of one direction of a message channel.
    func channelSchemaName(_ channel: OpenApiYamlOperation, direction: ApiChannelDirection) -> String {
        channelSchemaName(channel, suffix: "\(direction.schemaInfix)Message")
    }

    /// The envelope component of one channel message. Its wire name is the `type` constant, but may only differ from
    /// another's in punctuation, so the component has the name that generated code uses.
    func channelMessageSchemaName(_ channel: OpenApiYamlOperation, direction: ApiChannelDirection, message: ApiChannelMessage) -> String {
        channelSchemaName(channel, suffix: "\(direction.schemaInfix)\(message.propertyName.capitalCased)Message")
    }

    private func channelSchemaName(_ channel: OpenApiYamlOperation, suffix: String) -> String {
        let prefix = channel.componentPrefix(schemaName)
        return channel.separatesNames ? prefix + schemaName(for: suffix) : schemaName(for: prefix + suffix)
    }

    private mutating func register(_ dataType: ApiTypeSchema, typeName: String) {
        register(dataType, name: schemaName(for: typeName), typeName: typeName)
    }

    private mutating func register(_ dataType: ApiTypeSchema, name: String, typeName: String) {
        if let existing = schemas[name] {
            if placeholderNames.contains(name), isSameName(typeNames[name], typeName) {
                placeholderNames.remove(name)
                schemas[name] = dataType
            } else if existing.uuid == nil || existing.uuid != dataType.uuid {
                redeclaredSchemas.append((name, typeName, dataType))
            }
        } else {
            schemaOrder.append(name)
            schemas[name] = dataType
            typeNames[name] = typeName
        }
        registerNested(in: dataType)
    }

    private mutating func registerPlaceholder(typeName: String) {
        let name = schemaName(for: typeName)
        if schemas[name] == nil {
            schemaOrder.append(name)
            schemas[name] = .object(typeName: name, properties: [])
            typeNames[name] = typeName
            placeholderNames.insert(name)
        } else if !isSameName(typeNames[name], typeName) {
            redeclaredSchemas.append((name, typeName, .reference(typeName: typeName)))
        }
    }

    /// Generated types are capitalized, so a reference may differ from its declaration in the first letter.
    private func isSameName(_ first: String?, _ second: String) -> Bool {
        first?.capitalCased == second.capitalCased
    }

    private mutating func registerNested(in dataType: ApiTypeSchema) {
        if let valueType = dataType.openApiPatchableValueType {
            registerUsed(type: valueType)
            return
        }
        if let id = dataType.uuid, !visitedTypeIDs.insert(id).inserted {
            return
        }
        switch dataType {
            case let .object(_, properties, _, _, _, _):
                properties.forEach { registerUsed(type: $0.dataType) }
            case let .dynamicObject(_, _, _, _, objectTypes, _, _, _, extraProperties):
                objectTypes.forEach { registerUsed(type: $0.objectType) }
                extraProperties.forEach { registerUsed(type: $0.dataType) }
            case let .array(type),
                 let .keyedByString(type, _):
                registerUsed(type: type)
            case let .reference(typeName, _, _, _, nested):
                if let nested {
                    register(nested, typeName: typeName)
                } else {
                    registerPlaceholder(typeName: typeName)
                }
            case let .genericReference(_, genericTypes):
                genericTypes.forEach { registerUsed(type: $0) }
            default:
                return
        }
    }

    /// The type a reference stands for, or the type itself.
    func declaration(of dataType: ApiTypeSchema) -> ApiTypeSchema {
        guard case let .reference(typeName, _, _, _, resolved) = dataType else {
            return dataType
        }
        return resolved ?? schemas[schemaName(for: typeName)] ?? dataType
    }

    private func declaredSchemaName(for dataType: ApiTypeSchema) -> String? {
        switch dataType {
            case let .object(typeName, _, _, _, _, _),
                 let .stringEnum(typeName, _, _, _, _),
                 let .intEnum(typeName, _, _, _),
                 let .dynamicObject(typeName, _, _, _, _, _, _, _, _),
                 let .reference(typeName, _, _, _, _):
                schemaName(for: typeName)
            case let .genericReference(typeName, genericTypes):
                genericSchemaName(typeName: typeName, genericTypes: genericTypes)
            default:
                nil
        }
    }

    private static func sanitizedSchemaName(_ typeName: String) -> String {
        let parts = typeName.components(separatedBy: CharacterSet.alphanumerics.inverted)
        let joined = parts.filter { !$0.isEmpty }.map(\.capitalCased).joined()
        return joined.isEmpty ? "Value" : joined.map(asciiName).joined()
    }

    /// A component name only has ASCII letters, digits, `.`, `-` and `_`. An accent is dropped, and any other character
    /// becomes its code point.
    private static func asciiName(for character: Character) -> String {
        let scalars = String(character).decomposedStringWithCanonicalMapping.unicodeScalars
        if let base = scalars.first, base.isASCII {
            return String(base)
        }
        return scalars.map { String(format: "U%04X", $0.value) }.joined()
    }
}

private struct OpenApiYamlOperation {
    let moduleName: String
    let definitionName: String
    let operation: ApiOperation
    /// The operation's own placeholder names, and those of the path item it is documented under.
    let pathParameterNames: [String: String]
    /// Whether the `operationId` separates the names of the module, service and operation.
    var separatesNames = false

    func documentedName(of parameter: ApiParameter) -> String {
        parameter.location == .path ? pathParameterNames[parameter.rawName, default: parameter.rawName] : parameter.rawName
    }

    var tag: String {
        "\(moduleName).\(definitionName)"
    }

    /// The operation's name in errors.
    var name: String {
        names.joined(separator: ".")
    }

    var operationId: String {
        separatesNames ? names.map(\.capitalCased).joined(separator: "_") : names.joined().capitalCased
    }

    /// What the names of the operation's own components start with.
    func componentPrefix(_ schemaName: (String) -> String) -> String {
        separatesNames ? names.map(schemaName).joined(separator: "_") : operationId
    }

    private var names: [String] {
        [moduleName, definitionName, operation.name].filter { !$0.isEmpty }
    }
}

private final class OpenApiYamlWriter {
    private var lines: [String] = []
    private var indentLevel = 0

    var output: String {
        lines.joined(separator: "\n")
    }

    func line(_ value: String) {
        lines.append("\(indent)\(value)")
    }

    func scalar(_ key: String, _ value: some Any) {
        line("\(key): \(format(value))")
    }

    func map(_ key: String, body: () -> Void) {
        let before = lines.count
        line("\(key):")
        indented(body)
        if lines.count == before + 1 {
            lines[lines.count - 1] = "\(indent)\(key): {}"
        }
    }

    func list(_ key: String, body: () -> Void) {
        line("\(key):")
        indented(body)
    }

    func list(_ key: String, scalars: [some Any]) {
        if scalars.isEmpty {
            line("\(key): []")
            return
        }
        line("\(key):")
        indented {
            for scalar in scalars {
                line("- \(format(scalar))")
            }
        }
    }

    func list<T>(_ key: String, values: [T], item: (T) -> Void) {
        line("\(key):")
        indented {
            for value in values {
                line("-")
                indented {
                    item(value)
                }
            }
        }
    }

    func mapItem(body: () -> Void) {
        let before = lines.count
        line("-")
        indented(body)
        if lines.count == before + 1 {
            lines[lines.count - 1] = "\(indent)- {}"
        }
    }

    private var indent: String {
        String(repeating: "  ", count: indentLevel)
    }

    private func indented(_ body: () -> Void) {
        indentLevel += 1
        body()
        indentLevel -= 1
    }

    private func format(_ value: some Any) -> String {
        switch value {
            case let value as String:
                Self.quote(value)
            case let value as Bool:
                value ? "true" : "false"
            case let value as any BinaryInteger:
                "\(value)"
            case let value as Double:
                "\(value)"
            default:
                Self.quote("\(value)")
        }
    }

    /// A YAML double-quoted scalar on one line: line breaks and other non-printable characters are escaped.
    ///
    /// Every name of the contract is quoted, because readers take a plain `1.0`, `Null` or `yes` for another value.
    static func quote(_ value: String) -> String {
        let escaped = value.unicodeScalars.map { scalar in
            switch scalar {
                case "\\":
                    #"\\"#
                case "\"":
                    #"\""#
                case "\n":
                    #"\n"#
                case "\r":
                    #"\r"#
                case "\t":
                    #"\t"#
                case "\u{00}" ..< "\u{20}",
                     "\u{7F}" ..< "\u{A0}",
                     "\u{2028}",
                     "\u{2029}",
                     "\u{FEFF}":
                    String(format: #"\u%04X"#, scalar.value)
                default:
                    String(scalar)
            }
        }
        return "\"\(escaped.joined())\""
    }
}

/// A generic type of the generated runtimes that is an object in JSON.
private enum OpenApiYamlRuntimeType {
    case pagedResults(ApiTypeSchema)
    case localizedData(ApiTypeSchema)

    init?(typeName: String, genericTypes: [ApiTypeSchema]) {
        guard genericTypes.count == 1 else {
            return nil
        }
        switch typeName {
            case "PagedResults":
                self = .pagedResults(genericTypes[0])
            case "LocalizedData":
                self = .localizedData(genericTypes[0])
            default:
                return nil
        }
    }
}

private extension ApiParameter.DataType {
    var isArray: Bool {
        switch self {
            case .boolArray,
                 .stringArray,
                 .intArray,
                 .int16Array,
                 .int32Array,
                 .int64Array,
                 .uintArray,
                 .uint16Array,
                 .uint32Array,
                 .uint64Array,
                 .stringEnumArray,
                 .intEnumArray:
                true
            case .bool,
                 .string,
                 .int,
                 .int16,
                 .int32,
                 .int64,
                 .uint,
                 .uint16,
                 .uint32,
                 .uint64,
                 .stringEnumValue,
                 .intEnumValue,
                 .date,
                 .time,
                 .dateTime:
                false
        }
    }
}

private extension ApiTypeSchema {
    var openApiPatchableValueType: ApiTypeSchema? {
        guard case let .genericReference(typeName, types) = self,
              typeName == "PatchableValue", types.count == 1 else {
            return nil
        }
        return types.first
    }
}

private extension ApiChannelDirection {
    /// The direction's word in component schema names.
    var schemaInfix: String {
        switch self {
            case .client:
                "Client"
            case .server:
                "Server"
        }
    }
}

private extension ApiRequestBody {
    var dataType: ApiTypeSchema? {
        switch self {
            case let .json(type):
                type
            case .file:
                .url(nil)
            default:
                nil
        }
    }
}

private extension ApiResponseBody {
    var dataType: ApiTypeSchema? {
        switch self {
            case let .json(type):
                type
            default:
                nil
        }
    }
}

private extension Int {
    var canCarryResponseBody: Bool {
        !(100 ..< 200 ~= self || self == 204 || self == 205 || self == 304)
    }
}
