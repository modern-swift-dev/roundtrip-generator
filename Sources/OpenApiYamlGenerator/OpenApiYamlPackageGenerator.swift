import Foundation
import GeneratorBuilder
import GeneratorModels

// swiftlint:disable cyclomatic_complexity

/// Why ``OpenApiYamlPackageGenerator`` can't describe a package.
public enum OpenApiYamlPackageGeneratorError: Error, Equatable {
    /// A message channel and another operation have the same HTTP method and path. The value names both, such as `GET /users`.
    case duplicateMethodAndPath(String)
    /// Two different types would be the same component of `components/schemas`.
    case duplicateSchemaName(String)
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
                        yaml.map(OpenApiYamlWriter.quotedKey(name)) {
                            renderSchema(dataType, &yaml, context: &context)
                        }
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
        func rendered(_ dataType: ApiTypeSchema) -> String {
            var yaml = OpenApiYamlWriter()
            var context = context
            renderSchema(dataType, &yaml, context: &context)
            return yaml.output
        }

        for (name, dataType) in context.redeclaredSchemas {
            guard let first = context.schemas[name], rendered(first) == rendered(dataType) else {
                throw OpenApiYamlPackageGeneratorError.duplicateSchemaName(name)
            }
        }
        let channelSchemaNames = messageChannelOperations().flatMap { item -> [String] in
            guard let channel = item.operation.response.messageChannel else {
                return []
            }
            return [(ApiChannelDirection.client, channel.clientMessages), (.server, channel.serverMessages)].flatMap { direction, messages in
                [context.channelSchemaName(operationId: item.operationId, direction: direction)]
                    + messages.map { context.channelMessageSchemaName(operationId: item.operationId, direction: direction, message: $0) }
            }
        }
        var names = Set(context.schemaOrder)
        for name in channelSchemaNames where !names.insert(name).inserted {
            throw OpenApiYamlPackageGeneratorError.duplicateSchemaName(name)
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
                (message, context.channelMessageSchemaName(operationId: item.operationId, direction: direction, message: message))
            }
            yaml.map(OpenApiYamlWriter.quotedKey(context.channelSchemaName(operationId: item.operationId, direction: direction))) {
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
                            yaml.scalar(OpenApiYamlWriter.quotedKey(message.rawName), "#/components/schemas/\(envelope)")
                        }
                    }
                }
            }
            for (message, envelope) in envelopes {
                yaml.map(OpenApiYamlWriter.quotedKey(envelope)) {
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

    private func renderPaths(_ yaml: inout OpenApiYamlWriter, context: OpenApiYamlRenderContext) {
        let grouped = groupedOperations()
        for path in grouped.keys.sorted() {
            guard let operations = grouped[path] else {
                continue
            }
            yaml.map(OpenApiYamlWriter.quotedKey(path)) {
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
                    yaml.scalar("$ref", "#/components/schemas/\(context.channelSchemaName(operationId: item.operationId, direction: .client))")
                }
                yaml.map("serverMessages") {
                    yaml.scalar("$ref", "#/components/schemas/\(context.channelSchemaName(operationId: item.operationId, direction: .server))")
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

        let parameters = operation.expandedParameters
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
            repeatedMultipartParts: operation.repeatedMultipartParts,
            optionalMultipartParts: operation.optionalMultipartParts,
            textMultipartParts: operation.textMultipartParts,
            maxMultipartParts: operation.maxMultipartParts,
            &yaml,
            context: context,
        )
        yaml.map("responses") {
            for status in operation.acceptableStatuses.sorted() {
                yaml.map(OpenApiYamlWriter.quotedKey("\(status)")) {
                    yaml.scalar("description", OpenApiYamlStatusDescription.description(forStatus: status))
                    let success = operation.successResponses.first { $0.status == status }
                    if let success, !success.requiredHeaders.isEmpty {
                        yaml.map("headers") {
                            for header in success.requiredHeaders {
                                yaml.map(OpenApiYamlWriter.quotedKey(header)) {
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
                yaml.map(OpenApiYamlWriter.quotedKey("\(error.status)")) {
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
                        yaml.map(OpenApiYamlWriter.quotedKey(mimeType)) {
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
                        yaml.map(OpenApiYamlWriter.quotedKey("*/*")) {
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
                                        yaml.map(OpenApiYamlWriter.quotedKey(part)) {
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
                                renderSchema(dataType, &yaml, context: &mutableContext)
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
                    yaml.map(OpenApiYamlWriter.quotedKey(mimeType)) {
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
            case let .string(value):
                yaml.scalar("type", "string")
                if let value {
                    yaml.scalar("default", value)
                }
            case let .int(value):
                yaml.scalar("type", "integer")
                yaml.scalar("format", "int64")
                if let value {
                    yaml.scalar("default", value)
                }
            case let .int64(value):
                yaml.scalar("type", "integer")
                yaml.scalar("format", "int64")
                if let value {
                    yaml.scalar("default", value)
                }
            case let .int32(value):
                yaml.scalar("type", "integer")
                yaml.scalar("format", "int32")
                if let value {
                    yaml.scalar("default", value)
                }
            case let .int16(value):
                yaml.scalar("type", "integer")
                if let value {
                    yaml.scalar("default", value)
                }
            case let .int8(value):
                yaml.scalar("type", "integer")
                if let value {
                    yaml.scalar("default", value)
                }
            case let .uint(value):
                yaml.scalar("type", "integer")
                yaml.scalar("format", "int64")
                yaml.scalar("minimum", 0)
                if let value {
                    yaml.scalar("default", value)
                }
            case let .uint64(value):
                yaml.scalar("type", "integer")
                yaml.scalar("format", "int64")
                yaml.scalar("minimum", 0)
                if let value {
                    yaml.scalar("default", value)
                }
            case let .uint32(value):
                yaml.scalar("type", "integer")
                yaml.scalar("format", "int32")
                yaml.scalar("minimum", 0)
                if let value {
                    yaml.scalar("default", value)
                }
            case let .uint16(value):
                yaml.scalar("type", "integer")
                yaml.scalar("minimum", 0)
                if let value {
                    yaml.scalar("default", value)
                }
            case let .uint8(value):
                yaml.scalar("type", "integer")
                yaml.scalar("minimum", 0)
                if let value {
                    yaml.scalar("default", value)
                }
            case let .double(value):
                yaml.scalar("type", "number")
                yaml.scalar("format", "double")
                if let value {
                    yaml.scalar("default", value)
                }
            case .date:
                yaml.scalar("type", "string")
                yaml.scalar("format", "date-time")
            case .timelessDate:
                yaml.scalar("type", "string")
                yaml.scalar("format", "date")
            case .time:
                yaml.scalar("type", "string")
                yaml.scalar("format", "time-local")
            case let .url(value):
                yaml.scalar("type", "string")
                yaml.scalar("format", "uri")
                if let value {
                    yaml.scalar("default", value.absoluteString)
                }
            case let .bool(value):
                yaml.scalar("type", "boolean")
                yaml.scalar("default", value)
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
            case let .stringEnum(_, values, initialValue, _, supportGarbage):
                yaml.scalar("type", "string")
                yaml.list("enum", scalars: values.map(\.rawName))
                if let initialValue {
                    yaml.scalar("default", initialValue)
                }
                if supportGarbage {
                    yaml.scalar("x-supports-unknown-values", true)
                }
            case let .intEnum(_, values, initialValue, _):
                yaml.scalar("type", "integer")
                yaml.list("enum", scalars: values.map(\.rawValue))
                if let initialValue {
                    yaml.scalar("default", initialValue)
                }
            case let .array(type):
                yaml.scalar("type", "array")
                yaml.map("items") {
                    renderSchema(type, &yaml, context: &context)
                }
            case let .object(_, properties, _, _, _, _):
                renderObjectSchema(properties: properties, &yaml, context: &context)
            case let .dynamicObject(_, objectTypePropertyName, objectDataPropertyName, _, objectTypes, supportGarbage, _, _, extraProperties):
                yaml.map("discriminator") {
                    yaml.scalar("propertyName", objectTypePropertyName)
                }
                yaml.list("oneOf") {
                    for objectType in objectTypes {
                        yaml.mapItem {
                            yaml.scalar("type", "object")
                            yaml.map("properties") {
                                yaml.map(OpenApiYamlWriter.quotedKey(objectTypePropertyName)) {
                                    yaml.scalar("type", "string")
                                    yaml.list("enum", scalars: [objectType.objectTypeRawName])
                                }
                                yaml.map(OpenApiYamlWriter.quotedKey(objectDataPropertyName)) {
                                    renderSchema(objectType.objectType, &yaml, context: &context)
                                }
                                renderProperties(extraProperties, &yaml, context: &context)
                            }
                            yaml.list("required", scalars: [objectTypePropertyName, objectDataPropertyName] + requiredNames(extraProperties))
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

    private func renderObjectSchema(properties: [ApiModelProperty], _ yaml: inout OpenApiYamlWriter, context: inout OpenApiYamlRenderContext) {
        yaml.scalar("type", "object")
        if properties.contains(where: \.publishedAsField) {
            yaml.map("properties") {
                renderProperties(properties, &yaml, context: &context)
            }
            let required = requiredNames(properties)
            if !required.isEmpty {
                yaml.list("required", scalars: required)
            }
        }
    }

    private func renderProperties(_ properties: [ApiModelProperty], _ yaml: inout OpenApiYamlWriter, context: inout OpenApiYamlRenderContext) {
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
            yaml.map(OpenApiYamlWriter.quotedKey(property.rawName)) {
                if acceptsNull {
                    renderNullableSchema(dataType, enumeration: enumeration, &yaml, context: &context)
                } else {
                    renderSchema(dataType, &yaml, context: &context)
                    if let enumeration {
                        yaml.list("enum", scalars: enumeration)
                    }
                }
            }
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
                renderIntegerParameter(value, format: "int64", &yaml)
            case let .intArray(values):
                renderIntegerArrayParameter(values, format: "int64", &yaml)
            case let .int16(value):
                renderIntegerParameter(value, format: nil, &yaml)
            case let .int16Array(values):
                renderIntegerArrayParameter(values, format: nil, &yaml)
            case let .int32(value):
                renderIntegerParameter(value, format: "int32", &yaml)
            case let .int32Array(values):
                renderIntegerArrayParameter(values, format: "int32", &yaml)
            case let .int64(value):
                renderIntegerParameter(value, format: "int64", &yaml)
            case let .int64Array(values):
                renderIntegerArrayParameter(values, format: "int64", &yaml)
            case let .uint(value):
                renderUnsignedIntegerParameter(value, format: "int64", &yaml)
            case let .uintArray(values):
                renderUnsignedIntegerArrayParameter(values, format: "int64", &yaml)
            case let .uint16(value):
                renderUnsignedIntegerParameter(value, format: nil, &yaml)
            case let .uint16Array(values):
                renderUnsignedIntegerArrayParameter(values, format: nil, &yaml)
            case let .uint32(value):
                renderUnsignedIntegerParameter(value, format: "int32", &yaml)
            case let .uint32Array(values):
                renderUnsignedIntegerArrayParameter(values, format: "int32", &yaml)
            case let .uint64(value):
                renderUnsignedIntegerParameter(value, format: "int64", &yaml)
            case let .uint64Array(values):
                renderUnsignedIntegerArrayParameter(values, format: "int64", &yaml)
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

    private func renderIntegerParameter(_ value: some FixedWidthInteger?, format: String?, _ yaml: inout OpenApiYamlWriter) {
        yaml.scalar("type", "integer")
        if let format {
            yaml.scalar("format", format)
        }
        if let value {
            yaml.scalar("default", Int64(value))
        }
    }

    private func renderUnsignedIntegerParameter(_ value: (some FixedWidthInteger & UnsignedInteger)?, format: String?, _ yaml: inout OpenApiYamlWriter) {
        yaml.scalar("type", "integer")
        if let format {
            yaml.scalar("format", format)
        }
        yaml.scalar("minimum", 0)
        if let value {
            yaml.scalar("default", UInt64(value))
        }
    }

    private func renderIntegerArrayParameter(_ values: [some FixedWidthInteger]?, format: String?, _ yaml: inout OpenApiYamlWriter) {
        yaml.scalar("type", "array")
        yaml.map("items") {
            yaml.scalar("type", "integer")
            if let format {
                yaml.scalar("format", format)
            }
        }
        if let values {
            yaml.list("default", scalars: values.map { Int64($0) })
        }
    }

    private func renderUnsignedIntegerArrayParameter(_ values: [some FixedWidthInteger & UnsignedInteger]?, format: String?, _ yaml: inout OpenApiYamlWriter) {
        yaml.scalar("type", "array")
        yaml.map("items") {
            yaml.scalar("type", "integer")
            if let format {
                yaml.scalar("format", format)
            }
            yaml.scalar("minimum", 0)
        }
        if let values {
            yaml.list("default", scalars: values.map { UInt64($0) })
        }
    }

    /// The operations of each path item. OpenAPI forbids two paths that only name their placeholders differently, so the
    /// first operation's path stands for all of them.
    private func groupedOperations() -> [String: [OpenApiYamlOperation]] {
        var result: [String: [OpenApiYamlOperation]] = [:]
        var documentedPaths: [String: String] = [:]
        for module in package.modules {
            for definition in module.definitions {
                for operation in definition.operations {
                    guard case .relative = operation.path else {
                        continue
                    }
                    let path = openApiPath(for: operation)
                    let documentedPath = documentedPaths[path.blankingPlaceholders, default: path]
                    documentedPaths[path.blankingPlaceholders] = documentedPath
                    let item = OpenApiYamlOperation(
                        moduleName: module.name,
                        definitionName: definition.name,
                        operation: operation,
                        pathParameterNames: Dictionary(uniqueKeysWithValues: zip(path.placeholderNames, documentedPath.placeholderNames)),
                    )
                    result[documentedPath, default: []].append(item)
                }
            }
        }
        return result
    }

    private func openApiPath(for operation: ApiOperation) -> String {
        switch operation.path {
            case let .relative(path):
                return path.hasPrefix("/") ? path : "/\(path)"
            case let .absolute(path):
                guard let components = URLComponents(string: path) else {
                    return path.hasPrefix("/") ? path : "/\(path)"
                }
                var result = components.path.isEmpty ? "/" : components.path
                if let queryItems = components.queryItems, !queryItems.isEmpty {
                    let query = queryItems.map(\.name).joined(separator: ",")
                    result += "{?\(query)}"
                }
                return result
            case .runtime:
                return "/_runtime/{runtimeUrl}"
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
    /// Types declared under a name that another type already has.
    private(set) var redeclaredSchemas: [(name: String, dataType: ApiTypeSchema)] = []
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
                if let name = declaredSchemaName(for: dataType) {
                    register(dataType, name: name)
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
                    register(nested, name: schemaName(for: typeName))
                } else {
                    registerPlaceholder(typeName: typeName)
                }
            case let .genericReference(typeName, genericTypes):
                registerPlaceholder(typeName: genericSchemaName(typeName: typeName, genericTypes: genericTypes))
                genericTypes.forEach { registerUsed(type: $0) }
            case let .array(type):
                registerUsed(type: type)
            case let .keyedByString(type, _):
                registerUsed(type: type)
            default:
                register(dataType)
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
        let suffix = genericTypes
            .map { declaredSchemaName(for: $0) ?? "Value" }
            .joined()
        return schemaName(for: "\(typeName)\(suffix)")
    }

    /// The `oneOf` component that lists every message of one direction of a message channel.
    func channelSchemaName(operationId: String, direction: ApiChannelDirection) -> String {
        schemaName(for: "\(operationId)\(direction.schemaInfix)Message")
    }

    /// The envelope component of one channel message: its wire name is the `type` constant.
    func channelMessageSchemaName(operationId: String, direction: ApiChannelDirection, message: ApiChannelMessage) -> String {
        schemaName(for: "\(operationId)\(direction.schemaInfix)\(message.rawName.capitalCased)Message")
    }

    private mutating func register(_ dataType: ApiTypeSchema, name: String) {
        if let existing = schemas[name] {
            if placeholderNames.remove(name) != nil {
                schemas[name] = dataType
            } else if existing.uuid == nil || existing.uuid != dataType.uuid {
                redeclaredSchemas.append((name, dataType))
            }
        } else {
            schemaOrder.append(name)
            schemas[name] = dataType
        }
        registerNested(in: dataType)
    }

    private mutating func registerPlaceholder(typeName: String) {
        let name = schemaName(for: typeName)
        if schemas[name] == nil {
            schemaOrder.append(name)
            schemas[name] = .object(typeName: name, properties: [])
            placeholderNames.insert(name)
        }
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
                    register(nested, name: schemaName(for: typeName))
                } else {
                    registerPlaceholder(typeName: typeName)
                }
            case let .genericReference(typeName, genericTypes):
                registerPlaceholder(typeName: genericSchemaName(typeName: typeName, genericTypes: genericTypes))
                genericTypes.forEach { registerUsed(type: $0) }
            default:
                return
        }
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
        return joined.isEmpty ? "Value" : joined
    }
}

private struct OpenApiYamlOperation {
    let moduleName: String
    let definitionName: String
    let operation: ApiOperation
    /// The operation's own placeholder names, and those of the path item it is documented under.
    let pathParameterNames: [String: String]

    func documentedName(of parameter: ApiParameter) -> String {
        parameter.location == .path ? pathParameterNames[parameter.rawName, default: parameter.rawName] : parameter.rawName
    }

    var tag: String {
        "\(moduleName).\(definitionName)"
    }

    var operationId: String {
        "\(moduleName)\(definitionName)\(operation.name)".capitalCased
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
        line("\(key):")
        indented(body)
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

    static func quotedKey(_ key: String) -> String {
        if key.range(of: #"^[A-Za-z0-9_.-]+$"#, options: .regularExpression) != nil,
           key.range(of: #"^[0-9]+$"#, options: .regularExpression) == nil,
           key != "true",
           key != "false",
           key != "null" {
            return key
        }
        return quote(key)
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
    private static func quote(_ value: String) -> String {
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
