import Foundation
import GeneratorBuilder
import GeneratorModels
import KotlinSupport

/// Why ``KotlinAndroidApiPackageGenerator`` can't generate a package.
///
/// Problems that apply to every target are reported as `ApiValidationError` instead.
public enum KotlinAndroidGeneratorError: Error, LocalizedError, Equatable {
    /// The base package isn't a dot-separated list of identifiers.
    case invalidBasePackage(String)
    /// The Gradle module name has characters other than letters, numbers, `_` and `-`, or starts with `-`. Only standalone
    /// projects are checked.
    case invalidModuleName(String)
    /// The API package or the options would produce code that can't compile, such as duplicate names or paths, or an invalid
    /// Android namespace. The reason says which.
    case invalidPackage(reason: String)
    /// An external or generic type has no entry in ``KotlinAndroidGeneratorOptions/typeMappings``.
    case unresolvedExternalType(String)
    /// An operation can't be generated, for example because a parameter or event name collides with a generated member.
    case invalidOperation(operationName: String, reason: String)
    /// An operation decodes a response body but accepts a status that has none (1xx, 204, 205 or 304).
    case typedResponseWithBodylessStatus(operationName: String, statusCode: Int)
    /// ``KotlinAndroidGeneratorOptions/generateRuntime`` is `true` while the runtime package differs from the base package.
    case runtimeOutsideBasePackage(runtimePackage: String)

    /// A message describing the problem.
    public var errorDescription: String? {
        switch self {
            case let .invalidBasePackage(value):
                "Invalid KotlinAndroid base package: \(value)"
            case let .runtimeOutsideBasePackage(runtimePackage):
                "The runtime is generated into the base package; pass generateRuntime: false to use the runtime in \(runtimePackage)"
            case let .invalidModuleName(value):
                "Invalid Gradle module name: \(value)"
            case let .invalidPackage(reason):
                "Invalid KotlinAndroid package: \(reason)"
            case let .unresolvedExternalType(value):
                "Missing KotlinAndroid type mapping for external type: \(value)"
            case let .invalidOperation(operationName, reason):
                "KotlinAndroid operation \(operationName) \(reason)"
            case let .typedResponseWithBodylessStatus(operationName, statusCode):
                "KotlinAndroid operation \(operationName) has a typed response but accepts bodyless HTTP status \(statusCode)"
        }
    }
}

/// Generates an Android client, built on OkHttp and Retrofit, for an `ApiPackage`.
///
/// The output has a model file per data type, a service per API definition, a type per operation and, depending on the
/// options, the runtime, the Koin module, mocks and a Gradle project.
public struct KotlinAndroidApiPackageGenerator {
    /// The package being generated, without its backend-only operations and the models only they use.
    public let package: ApiPackage
    /// The generator options.
    public let options: KotlinAndroidGeneratorOptions

    /// The package and options are immutable; build lookup tables once, not per reference.
    private var declaredTypePackagesByID: [UUID: String] = [:]

    /// Creates a generator. Backend-only operations are removed from `package`.
    public init(package: ApiPackage, options: KotlinAndroidGeneratorOptions = .init()) {
        self.package = package.clientAudiencePackage
        self.options = options
        declaredTypePackagesByID = makeDeclaredTypePackagesByID()
    }

    /// Generates the files and writes them under the package's `targetDirUrl`.
    ///
    /// With ``KotlinAndroidGeneratedFileOverwritePolicy/replaceManagedFiles``, it then deletes generated `.kt` files in the
    /// base package directory and its subdirectories that this run didn't produce. Don't nest the base package of another
    /// client inside this one.
    ///
    /// - Throws: Whatever ``generatedFiles()`` throws, ``KotlinAndroidGeneratedTextFileError`` or a file system error. Files
    ///   are written one at a time, so a failure can leave some of them written.
    public func write() throws {
        let files = try generatedFiles()
        for file in files {
            try file.write(to: package.targetDirUrl, overwritePolicy: options.gradle.overwritePolicy)
        }
        if options.gradle.overwritePolicy == .replaceManagedFiles {
            // Only this client's base package: another client, such as one per API major, may share the source root.
            try GeneratedFiles.removeStale(
                in: sourcePath(packageName: options.basePackage),
                of: package.targetDirUrl,
                generator: .android,
                keeping: files.map(\.relativePath),
                where: { path, _ in path.hasSuffix(".kt") },
            )
        }
    }

    /// Validates the package and returns the files without writing anything.
    ///
    /// No model files are written for types that referenced modules or common references supply.
    ///
    /// - Returns: The files, with paths relative to the output directory.
    /// - Throws: ``KotlinAndroidGeneratorError``, or `ApiValidationError` if the package breaks a rule shared by all targets or
    ///   still has operations that belong to API majors.
    public func generatedFiles() throws -> [KotlinAndroidGeneratedTextFile] {
        try package.requireResolvedMajors()
        try validate()
        let sourceBasePath = sourcePath(packageName: options.basePackage)
        var files = options.layout == .standaloneProject ? gradleFiles() : []
        var generatedModelIDs: Set<UUID> = []
        let excludedNestedTypeIDs = topLevelModelTypeIDs
        let suppliedTypeIDs = Set((package.commonReferences + package.referencedModules.flatMap(\.allKotlinAndroidDataTypes)).compactMap(\.declaredKotlinTypeID))

        func appendModelFile(sourceBasePath: String, packageName: String, dataType: ApiTypeSchema) {
            if let uuid = dataType.declaredKotlinTypeID,
               suppliedTypeIDs.contains(uuid) || generatedModelIDs.contains(uuid) {
                return
            }
            guard let file = modelFile(
                sourceBasePath: sourceBasePath,
                packageName: packageName,
                dataType: dataType,
                excludedNestedTypeIDs: excludedNestedTypeIDs,
            ) else {
                return
            }
            if let uuid = dataType.declaredKotlinTypeID {
                generatedModelIDs.insert(uuid)
            }
            files.append(file)
        }

        if options.generateRuntime {
            files.append(sourceFile(sourceBasePath: sourceBasePath, name: "ApiRuntime.kt", node: KotlinAndroidRuntimeEmitter().kotlinCode(packageName: options.basePackage)))
        }

        let aggregateModules = package.referencedModules + package.modules
        let modulesWithDefinitions = aggregateModules.filter { !$0.definitions.isEmpty }
        if package.generateApiModules, !modulesWithDefinitions.isEmpty {
            let aggregate = KotlinAndroidApiAggregateServiceEmitter(modules: modulesWithDefinitions)
            files.append(sourceFile(
                sourceBasePath: sourceBasePath,
                name: "ApiModules.kt",
                node: aggregate.kotlinCode(packageName: options.basePackage, imports: aggregateImports(modulesWithDefinitions)),
            ))
        }

        if options.generateKoinModule {
            files.append(sourceFile(
                sourceBasePath: sourceBasePath,
                name: "ApiKoinModule.kt",
                node: KotlinAndroidKoinEmitter(package: package, options: options).kotlinCode(packageName: options.basePackage, imports: koinImports(modulesWithDefinitions)),
            ))
        }

        for dataType in package.references {
            appendModelFile(sourceBasePath: sourceBasePath, packageName: options.basePackage, dataType: dataType)
        }

        for module in package.modules {
            let modulePackage = packageName(module: module)
            for dataType in module.references {
                appendModelFile(sourceBasePath: sourcePath(packageName: "\(modulePackage).shared"), packageName: "\(modulePackage).shared", dataType: dataType)
            }

            for definition in module.definitions {
                let definitionPackage = packageName(module: module, definition: definition)
                let definitionPath = sourcePath(packageName: definitionPackage)
                let modelPackage = "\(definitionPackage).models"
                for dataType in definition.referencedTypes + definition.operationDeclaredTypes {
                    appendModelFile(sourceBasePath: sourcePath(packageName: modelPackage), packageName: modelPackage, dataType: dataType)
                }

                let service = KotlinAndroidApiServiceEmitter(definition: definition, moduleName: module.name, options: options)
                files.append(sourceFile(
                    sourceBasePath: definitionPath,
                    name: "\(definition.kotlinApiTypeName(moduleName: module.name)).kt",
                    node: service.kotlinCode(packageName: definitionPackage, imports: serviceImports(module: module, definition: definition)),
                ))

                for operation in definition.operations {
                    let emitter = KotlinAndroidOperationEmitter(operation: operation, options: options)
                    files.append(sourceFile(
                        sourceBasePath: definitionPath,
                        name: "\(operation.kotlinOperationTypeName).kt",
                        node: emitter.kotlinCode(
                            packageName: definitionPackage,
                            imports: operationImports(operation, currentPackage: definitionPackage)
                                + eventImports(operation, currentPackage: definitionPackage)
                                + channelMessageImports(operation, currentPackage: definitionPackage),
                        ),
                    ))
                }
            }
        }

        if options.generateMocks {
            files.append(sourceFile(
                sourceBasePath: sourcePath(packageName: "\(options.basePackage).testing"),
                name: "ApiModulesMocks.kt",
                node: KotlinAndroidApiMocksEmitter(package: package, options: options, declaredTypePackages: declaredTypePackagesByID).kotlinCode(packageName: "\(options.basePackage).testing"),
            ))
        }
        try validateGeneratedFilePaths(files)
        return files
    }

    private func validate() throws {
        try package.validateContract()
        guard options.basePackage.isValidKotlinAndroidPackage else {
            throw KotlinAndroidGeneratorError.invalidBasePackage(options.basePackage)
        }
        guard options.runtimePackage.isValidKotlinAndroidPackage else {
            throw KotlinAndroidGeneratorError.invalidPackage(reason: "invalid runtime package \(options.runtimePackage)")
        }
        if options.generateRuntime, options.runtimePackage != options.basePackage {
            throw KotlinAndroidGeneratorError.runtimeOutsideBasePackage(runtimePackage: options.runtimePackage)
        }
        if options.layout == .standaloneProject, let namespace = options.gradle.namespace, !namespace.isValidKotlinAndroidPackage {
            throw KotlinAndroidGeneratorError.invalidPackage(reason: "has invalid Android namespace: \(namespace)")
        }
        guard options.layout == .existingProject || options.gradle.moduleName.isValidGradleModuleName else {
            throw KotlinAndroidGeneratorError.invalidModuleName(options.gradle.moduleName)
        }
        try validateGeneratedNames()
        try validateGeneratedDataTypes()
        for typeName in unresolvedExternalTypeNames() {
            throw KotlinAndroidGeneratorError.unresolvedExternalType(typeName)
        }
        for operation in allOperations() {
            try validate(operation: operation)
            if case .json(nil) = operation.response {
                throw KotlinAndroidGeneratorError.invalidOperation(
                    operationName: operation.name,
                    reason: "has a typed response without a data type",
                )
            }
            if operation.response.dataType != nil,
               let statusCode = operation.clientAcceptableStatuses.first(where: \.isHttpBodylessStatus) {
                throw KotlinAndroidGeneratorError.typedResponseWithBodylessStatus(operationName: operation.name, statusCode: statusCode)
            }
        }
    }

    private func validateGeneratedNames() throws {
        let aggregateModules = package.referencedModules + package.modules
        try validateUnique(
            aggregateModules.map(\.kotlinApiModuleTypeName),
            reason: "has duplicate module type names",
        )
        try validateUnique(
            aggregateModules.map(\.kotlinModulePropertyName),
            reason: "has duplicate module property names",
        )
        try validateUnique(
            aggregateModules.map { packageName(module: $0) },
            reason: "has duplicate module package names",
        )

        for module in aggregateModules {
            try validateUnique(
                module.definitions.map { $0.kotlinApiTypeName(moduleName: module.name) },
                reason: "module \(module.name) has duplicate API type names",
            )
            try validateUnique(
                module.definitions.map(\.kotlinApiPropertyName),
                reason: "module \(module.name) has duplicate API property names",
            )
            try validateUnique(
                module.definitions.map { packageName(module: module, definition: $0) },
                reason: "module \(module.name) has duplicate definition package names",
            )
        }

        for module in package.modules {
            for definition in module.definitions {
                try validateUnique(
                    definition.operations.map(\.kotlinOperationTypeName),
                    reason: "definition \(definition.name) has duplicate operation type names",
                )
                try validateUnique(
                    definition.operations.map(\.kotlinMethodName),
                    reason: "definition \(definition.name) has duplicate operation method names",
                )
            }
        }
    }

    private func validateGeneratedDataTypes() throws {
        var visitedTypeIDs: Set<UUID> = []
        let packageReferences = package.commonReferences + package.references
        guard packageReferences.allSatisfy(\.isKotlinAndroidReferenceable) else {
            let invalidTypes = packageReferences.filter { !$0.isKotlinAndroidReferenceable }.compactMap(\.typeName)
            throw KotlinAndroidGeneratorError.invalidPackage(reason: "package references are not all referenceable: \(invalidTypes)")
        }
        for module in package.modules {
            guard module.references.allSatisfy(\.isKotlinAndroidReferenceable) else {
                let invalidTypes = module.references.filter { !$0.isKotlinAndroidReferenceable }.compactMap(\.typeName)
                throw KotlinAndroidGeneratorError.invalidPackage(
                    reason: "module \(module.name) references are not all referenceable: \(invalidTypes)",
                )
            }
            for definition in module.definitions {
                guard definition.referencedTypes.allSatisfy(\.isKotlinAndroidReferenceable) else {
                    let invalidTypes = definition.referencedTypes.filter { !$0.isKotlinAndroidReferenceable }.compactMap(\.typeName)
                    throw KotlinAndroidGeneratorError.invalidPackage(
                        reason: "definition \(definition.name) references are not all referenceable: \(invalidTypes)",
                    )
                }
            }
        }
        for dataType in packageReferences + package.modules.flatMap(\.allKotlinAndroidDataTypes) {
            try validateGeneratedDataType(dataType, visitedTypeIDs: &visitedTypeIDs)
        }
    }

    private func validateGeneratedDataType(_ dataType: ApiTypeSchema, visitedTypeIDs: inout Set<UUID>) throws {
        if let typeName = dataType.typeName,
           options.mapping(for: typeName) != nil {
            return
        }
        if let uuid = dataType.declaredKotlinTypeID,
           !visitedTypeIDs.insert(uuid).inserted {
            return
        }

        switch dataType {
            case let .object(typeName, properties, _, _, _, _):
                let fields = properties.filter(\.publishedAsField)
                try validateUnique(
                    properties.map(\.propertyName.kotlinPropertyName),
                    reason: "model \(typeName) has duplicate property names",
                )
                try fields.forEach { try validateGeneratedDataType($0.dataType, visitedTypeIDs: &visitedTypeIDs) }

            case let .stringEnum(typeName, values, _, _, supportGarbage):
                let caseNames = values.map(\.name.kotlinEnumCaseName) + (supportGarbage ? ["Garbage"] : [])
                try validateUnique(caseNames, reason: "enum \(typeName) has duplicate case names")

            case let .intEnum(typeName, values, _, _):
                let caseNames = values.map { value in
                    if let name = value.name, !name.isEmpty {
                        return name.kotlinEnumCaseName
                    }
                    return value.rawValue.description.kotlinEnumCaseName
                }
                try validateUnique(caseNames, reason: "enum \(typeName) has duplicate case names")

            case let .dynamicObject(typeName, objectTypePropertyName, objectDataPropertyName, alternateObjectDataPropertyName, objectTypes, supportGarbage, _, _, extraProperties):
                let typeNames = objectTypes.map(\.objectTypeName.kotlinTypeName) + (supportGarbage ? ["Garbage"] : [])
                try validateUnique(typeNames, reason: "dynamic object \(typeName) has duplicate subtype names")
                let extraFields = extraProperties
                let payloadFields = ["payload"] + extraProperties.map(\.propertyName.kotlinPropertyName)
                try validateUnique(payloadFields, reason: "dynamic object \(typeName) has duplicate payload property names")
                let reservedRawNames = [objectTypePropertyName, objectDataPropertyName, alternateObjectDataPropertyName]
                let reservedPropertyNames = Set(reservedRawNames.map(\.kotlinPropertyName))
                let reservedExtraPropertyNames = Set(extraProperties.map(\.propertyName.kotlinPropertyName)).intersection(reservedPropertyNames)
                guard reservedExtraPropertyNames.isEmpty else {
                    throw KotlinAndroidGeneratorError.invalidPackage(
                        reason: "dynamic object \(typeName) has extra property names that collide with reserved names: \(reservedExtraPropertyNames.sorted())",
                    )
                }
                try objectTypes.forEach { try validateGeneratedDataType($0.objectType, visitedTypeIDs: &visitedTypeIDs) }
                try extraFields.forEach { try validateGeneratedDataType($0.dataType, visitedTypeIDs: &visitedTypeIDs) }

            case let .array(type),
                 let .keyedByString(type, _):
                try validateGeneratedDataType(type, visitedTypeIDs: &visitedTypeIDs)

            case let .genericReference(_, types):
                try types.forEach { try validateGeneratedDataType($0, visitedTypeIDs: &visitedTypeIDs) }

            case let .reference(_, _, _, _, dataType):
                if let dataType {
                    try validateGeneratedDataType(dataType, visitedTypeIDs: &visitedTypeIDs)
                }

            default:
                break
        }
    }

    private func validateGeneratedFilePaths(_ files: [KotlinAndroidGeneratedTextFile]) throws {
        let paths = GeneratedFiles.collidingPaths(files.map(\.relativePath))
        guard paths.isEmpty else {
            throw KotlinAndroidGeneratorError.invalidPackage(reason: "has duplicate generated file paths, ignoring case: \(paths)")
        }
    }

    private func validateUnique(_ values: [some Comparable & Hashable], reason: String) throws {
        let duplicates = duplicateValues(values)
        guard duplicates.isEmpty else {
            throw KotlinAndroidGeneratorError.invalidPackage(reason: "\(reason): \(duplicates.sorted())")
        }
    }

    private func duplicateValues<T: Hashable>(_ values: [T]) -> Set<T> {
        var seen: Set<T> = []
        var duplicates: Set<T> = []
        for value in values {
            guard seen.insert(value).inserted else {
                duplicates.insert(value)
                continue
            }
        }
        return duplicates
    }

    private func validate(operation: ApiOperation) throws {
        let parameters = operation.expandedParameters
        let propertyNames = parameters.map(\.propertyName.kotlinPropertyName)
        guard Set(propertyNames).count == propertyNames.count else {
            throw invalidOperation(operation, "has duplicate parameter property names")
        }

        let generatedNameCollisions = Set(propertyNames).intersection(kotlinGeneratedRequestMemberNames(operation: operation))
        guard generatedNameCollisions.isEmpty else {
            throw invalidOperation(
                operation,
                "has parameter names that collide with generated request members: \(generatedNameCollisions.sorted())",
            )
        }

        try validateEventNames(operation)
        try validateChannelMessageNames(operation)
        try validateMultipartParts(operation)
    }

    /// Event classes are nested in the operation's `Event` interface, beside its companion object, so a class
    /// named like that interface, its companion's `List`/`ApiStreamEventType` references, or any type that an
    /// event's Kotlin data declaration refers to would shadow it.
    private func validateEventNames(_ operation: ApiOperation) throws {
        guard let stream = operation.response.eventStream else {
            return
        }
        let referencedNames = stream.events.compactMap(\.dataType).flatMap { dataType in
            dataType.kotlinTypeDeclaration(mappings: options.typeMappings)
                .split { !$0.isLetter && !$0.isNumber && $0 != "_" }
                .map(String.init)
        }
        let reservedNames = Set(["Event", "Companion", "List", "ApiStreamEventType"] + referencedNames)
        let collisions = Set(stream.events.map(\.kotlinTypeName)).intersection(reservedNames)
        guard collisions.isEmpty else {
            throw invalidOperation(operation, "has event names that shadow generated or referenced types: \(collisions.sorted())")
        }
    }

    /// Message classes are nested in the operation's `ClientMessage` and `ServerMessage` interfaces, beside the
    /// companion object kotlinx.serialization generates for them, so a class named like either interface, that
    /// companion, an annotation or a type its data declaration refers to would shadow that name.
    private func validateChannelMessageNames(_ operation: ApiOperation) throws {
        guard let channel = operation.response.messageChannel else {
            return
        }
        let messages = channel.clientMessages + channel.serverMessages
        let referencedNames = messages.compactMap(\.dataType).flatMap { dataType in
            dataType.kotlinTypeDeclaration(mappings: options.typeMappings)
                .split { !$0.isLetter && !$0.isNumber && $0 != "_" }
                .map(String.init)
        }
        let reservedNames = ["ClientMessage", "ServerMessage", "Companion", "Serializable", "SerialName"]
        let collisions = Set(messages.map(\.kotlinTypeName)).intersection(reservedNames + referencedNames)
        guard collisions.isEmpty else {
            throw invalidOperation(operation, "has channel message names that shadow generated or referenced types: \(collisions.sorted())")
        }
    }

    private func validateMultipartParts(_ operation: ApiOperation) throws {
        guard case let .multiPart(parts) = operation.request else {
            return
        }
        let setterNames = parts.map { "with\($0.capitalCased)" }
        guard Set(setterNames).count == setterNames.count else {
            throw invalidOperation(operation, "has multipart part names that generate duplicate setters")
        }
    }

    private func kotlinGeneratedRequestMemberNames(operation: ApiOperation) -> Set<String> {
        var names: Set = [
            "headers",
            "queryParameters",
            "requestPath",
            "toApiRequest",
            "request",
            "adaptedRequest",
            "client"
        ]
        if requestRequiresProgress(operation.request) {
            names.insert("progress")
        }
        if KotlinAndroidOperationEmitter(operation: operation, options: options).hasPagedResultsResponse {
            names.insert("currentPage")
        }
        if operation.path.isRuntime {
            names.insert("requestUrl")
        }
        if operation.response.eventStream?.resumable == true {
            names.insert("lastEventId")
        }
        if operation.request.hasKotlinAndroidBody {
            names.insert("body")
        }
        if let contentTypePropertyName = operation.request.contentTypePropertyName {
            names.insert(contentTypePropertyName)
        }
        if case let .multiPart(parts) = operation.request {
            names.formUnion(parts.map { "with\($0.capitalCased)" })
        }
        return names
    }

    private func invalidOperation(_ operation: ApiOperation, _ reason: String) -> KotlinAndroidGeneratorError {
        .invalidOperation(operationName: operation.name, reason: reason)
    }

    private func gradleFiles() -> [KotlinAndroidGeneratedTextFile] {
        KotlinAndroidGradleProjectEmitter(options: options).generatedFiles()
    }

    private func modelFile(
        sourceBasePath: String,
        packageName: String,
        dataType: ApiTypeSchema,
        excludedNestedTypeIDs: Set<UUID>,
    ) -> KotlinAndroidGeneratedTextFile? {
        guard let typeName = dataType.typeName,
              options.mapping(for: typeName) == nil else {
            return nil
        }
        let emitter = KotlinAndroidModelEmitter(
            dataType: dataType,
            options: options,
            excludedNestedTypeIDs: excludedNestedTypeIDs,
        )
        guard let declaration = emitter.declaration else {
            return nil
        }
        var imports = emitter.imports
            .union(localTypeImports(for: dataType, currentPackage: packageName, excludingTypeName: typeName))
        if dataType.needsKotlinAndroidIdentifiableImport {
            imports.formUnion(runtimeImports(["Identifiable"], currentPackage: packageName))
        }
        let contents = KotlinAndroidFileEmitter.render(
            packageName: packageName,
            imports: Array(imports),
            body: declaration,
        )
        return KotlinAndroidGeneratedTextFile(relativePath: "\(sourceBasePath)/\(typeName.kotlinTypeName).kt", contents: contents)
    }

    private func sourceFile(sourceBasePath: String, name: String, node: any Node) -> KotlinAndroidGeneratedTextFile {
        KotlinAndroidGeneratedTextFile(relativePath: "\(sourceBasePath)/\(name)", contents: node.toString())
    }

    private func managed(_ content: String, commentPrefix: String = "//") -> String {
        "\(commentPrefix) Generated code. Do not edit.\n\(content)\n"
    }

    private var sourceRoot: String {
        options.layout == .standaloneProject
            ? "\(options.gradle.moduleName)/src/main/kotlin"
            : "src/main/kotlin"
    }

    private func sourcePath(packageName: String) -> String {
        "\(sourceRoot)/\(packageName.packagePath)"
    }

    private func packageName(module: ApiModule? = nil, definition: ApiService? = nil) -> String {
        var segments = [options.basePackage]
        if let module, !module.name.isEmpty {
            segments.append(module.name.kotlinPackageSegment)
        }
        if let definition {
            segments.append(definition.name.kotlinPackageSegment)
        }
        return segments.joined(separator: ".")
    }

    private func aggregateImports(_ modules: [ApiModule]) -> [String] {
        var imports = Set(modules.flatMap { module in
            module.definitions.flatMap { definition in
                let packageName = packageName(module: module, definition: definition)
                return [
                    "\(packageName).\(definition.kotlinApiTypeName(moduleName: module.name))",
                    "\(packageName).\(definition.kotlinApiServiceTypeName(moduleName: module.name))"
                ]
            }
        })
        imports.formUnion(runtimeImports(["ApiError", "RestClient"], currentPackage: options.basePackage))
        imports.insert("kotlinx.coroutines.flow.MutableSharedFlow")
        imports.insert("kotlinx.coroutines.flow.SharedFlow")
        return Array(imports)
    }

    private func koinImports(_ modules: [ApiModule]) -> [String] {
        Array(Set(modules.flatMap { module in
            module.definitions.flatMap { definition in
                let packageName = packageName(module: module, definition: definition)
                return [
                    "\(packageName).\(definition.kotlinApiTypeName(moduleName: module.name))",
                    "\(packageName).\(definition.kotlinApiServiceTypeName(moduleName: module.name))"
                ]
            }
        }))
    }

    private func serviceImports(module: ApiModule, definition: ApiService) -> [String] {
        let currentPackage = packageName(module: module, definition: definition)
        var imports: Set<String> = []
        imports.formUnion(runtimeImports(["ApiOperationResult", "ApiResponse", "ApiResponseType", "RestClient"], currentPackage: currentPackage))
        if definition.operations.contains(where: { requestRequiresProgress($0.request) }) {
            imports.formUnion(runtimeImports(["ApiProgress"], currentPackage: currentPackage))
        }
        if definition.operations.contains(where: { KotlinAndroidOperationEmitter(operation: $0, options: options).hasPagedResultsResponse }) {
            imports.formUnion(runtimeImports(["ApiError", "ApiRequest", "ApiRequestConvertible", "ApiRequestPath"], currentPackage: currentPackage))
        }
        let decodedResponseTypes = definition.operations.filter { $0.response.eventStream == nil }.compactMap(\.response.dataType)
        imports.formUnion(serializerImports(decodedResponseTypes))
        if definition.operations.contains(where: { $0.response.eventStream != nil }) {
            imports.formUnion(runtimeImports(["StreamMessage"], currentPackage: currentPackage))
            imports.formUnion(["Flow", "emitAll", "flow", "map"].map { "kotlinx.coroutines.flow.\($0)" })
        }
        if definition.operations.contains(where: { $0.response.messageChannel != nil }) {
            imports.formUnion(runtimeImports(["MessageChannel"], currentPackage: currentPackage))
        }
        for operation in definition.operations {
            imports.formUnion(operationImports(operation, currentPackage: currentPackage))
            if let responseType = operation.response.dataType {
                imports.formUnion(responseType.kotlinTypeImports(mappings: options.typeMappings))
                imports.formUnion(localTypeImports(for: responseType, currentPackage: currentPackage))
            }
        }
        return Array(imports)
    }

    private func operationImports(_ operation: ApiOperation, currentPackage: String) -> [String] {
        var imports: Set<String> = []
        imports.formUnion(operation.extraImports.map(\.name).filter(\.isValidKotlinAndroidImport))
        imports.formUnion(runtimeImports(["ApiRequest", "ApiRequestConvertible", "ApiRequestPath"], currentPackage: currentPackage))
        if operation.expandedParameters.contains(where: { $0.location == .path }) {
            imports.formUnion(runtimeImports(["toApiPathSegment"], currentPackage: currentPackage))
        }
        if operation.expandedParameters.contains(where: { $0.location == .query || $0.location == .header || $0.location == .cookie }) {
            imports.formUnion(runtimeImports(["toApiFormValue"], currentPackage: currentPackage))
        }
        if operation.expandedParameters.contains(where: { $0.location == .cookie }) {
            imports.formUnion(runtimeImports(["toCookieHeader"], currentPackage: currentPackage))
        }
        let emitter = KotlinAndroidOperationEmitter(operation: operation, options: options)
        if emitter.holdsBinaryBody {
            imports.formUnion(kotlinContentEqualityImports(runtimePackage: options.runtimePackage))
        }
        switch operation.request {
            case let .json(type) where type != nil:
                imports.formUnion(runtimeImports(["apiBodySerializer"], currentPackage: currentPackage))
                imports.formUnion(type.flatMap(emitter.explicitSerializer)?.imports ?? [])
            case .file:
                imports.formUnion(runtimeImports(["ApiUploadSource"], currentPackage: currentPackage))
            case .multiPart:
                imports.formUnion(runtimeImports(["MultipartBody"], currentPackage: currentPackage))
            default:
                break
        }
        for parameter in operation.expandedParameters {
            imports.formUnion(parameter.dataType.kotlinOperationImports(mappings: options.typeMappings))
            imports.formUnion(localTypeImports(for: parameter.dataType, currentPackage: currentPackage))
        }
        if let requestType = operation.request.dataType {
            imports.formUnion(requestType.kotlinTypeImports(mappings: options.typeMappings))
            imports.formUnion(localTypeImports(for: requestType, currentPackage: currentPackage))
        }
        return Array(imports)
    }

    private func eventImports(_ operation: ApiOperation, currentPackage: String) -> [String] {
        guard operation.response.eventStream != nil else {
            return []
        }
        var imports = runtimeImports(["ApiStreamEventType"], currentPackage: currentPackage)
        imports.formUnion(serializerImports(operation.response.dataTypes))
        let emitter = KotlinAndroidOperationEmitter(operation: operation, options: options)
        for eventType in operation.response.dataTypes {
            imports.formUnion(emitter.dataProperty(eventType).imports)
            imports.formUnion(eventType.kotlinTypeImports(mappings: options.typeMappings))
            imports.formUnion(localTypeImports(for: eventType, currentPackage: currentPackage))
        }
        return Array(imports)
    }

    private func channelMessageImports(_ operation: ApiOperation, currentPackage: String) -> [String] {
        guard let channel = operation.response.messageChannel else {
            return []
        }
        var imports: Set = ["kotlinx.serialization.SerialName", "kotlinx.serialization.Serializable"]
        let emitter = KotlinAndroidOperationEmitter(operation: operation, options: options)
        for messageType in channel.dataTypes {
            imports.formUnion(emitter.dataProperty(messageType).imports)
            imports.formUnion(messageType.kotlinTypeImports(mappings: options.typeMappings))
            imports.formUnion(localTypeImports(for: messageType, currentPackage: currentPackage))
        }
        return Array(imports)
    }

    /// Imports the serializers of whole values of these types.
    private func serializerImports(_ dataTypes: [ApiTypeSchema]) -> Set<String> {
        dataTypes.reduce(into: []) { imports, dataType in
            imports.formUnion(
                dataType.kotlinExplicitSerializer(mappings: options.typeMappings, runtimePackage: options.runtimePackage)?.imports
                    ?? ["kotlinx.serialization.serializer"],
            )
        }
    }

    private func requestRequiresProgress(_ request: ApiRequestBody) -> Bool {
        switch request {
            case .file,
                 .binary,
                 .multiPart:
                true
            default:
                false
        }
    }

    private func runtimeImports(_ names: [String], currentPackage: String) -> Set<String> {
        guard currentPackage != options.runtimePackage else {
            return []
        }
        return Set(names.map { "\(options.runtimePackage).\($0)" })
    }

    private func localTypeImports(for dataType: ApiTypeSchema?, currentPackage: String, excludingTypeName: String? = nil) -> Set<String> {
        guard let dataType else {
            return []
        }
        switch dataType {
            case let .array(type):
                return localTypeImports(for: type, currentPackage: currentPackage, excludingTypeName: excludingTypeName)
            case let .keyedByString(type, _):
                return localTypeImports(for: type, currentPackage: currentPackage, excludingTypeName: excludingTypeName)
            case let .genericReference(typeName, types):
                var imports = types
                    .map { localTypeImports(for: $0, currentPackage: currentPackage, excludingTypeName: excludingTypeName) }
                    .reduce(Set<String>()) { $0.union($1) }
                imports.formUnion(mappedTypeImports(apiTypeName: typeName, currentPackage: currentPackage, excludingTypeName: excludingTypeName))
                return imports
            case let .reference(typeName, _, imports, uuid, dataType):
                if options.mapping(for: typeName) != nil {
                    return mappedTypeImports(apiTypeName: typeName, currentPackage: currentPackage, excludingTypeName: excludingTypeName)
                }
                if let dataType {
                    return localTypeImports(for: dataType, currentPackage: currentPackage, excludingTypeName: excludingTypeName)
                }
                var localImports = Set(imports.map(\.name))
                localImports.formUnion(mappedTypeImports(apiTypeName: typeName, currentPackage: currentPackage, excludingTypeName: excludingTypeName))
                localImports.formUnion(declaredTypeImport(typeName: typeName, uuid: uuid, currentPackage: currentPackage, excludingTypeName: excludingTypeName))
                return localImports
            case let .object(typeName, properties, _, _, _, uuid):
                if options.mapping(for: typeName) != nil {
                    return mappedTypeImports(apiTypeName: typeName, currentPackage: currentPackage, excludingTypeName: excludingTypeName)
                }
                var imports = declaredTypeImport(typeName: typeName, uuid: uuid, currentPackage: currentPackage, excludingTypeName: excludingTypeName)
                imports.formUnion(
                    properties
                        .filter(\.publishedAsField)
                        .map { localTypeImports(for: $0.dataType, currentPackage: currentPackage, excludingTypeName: excludingTypeName) }
                        .reduce(Set<String>()) { $0.union($1) },
                )
                return imports
            case let .stringEnum(typeName, _, _, uuid, _),
                 let .intEnum(typeName, _, _, uuid):
                if options.mapping(for: typeName) != nil {
                    return mappedTypeImports(apiTypeName: typeName, currentPackage: currentPackage, excludingTypeName: excludingTypeName)
                }
                return declaredTypeImport(typeName: typeName, uuid: uuid, currentPackage: currentPackage, excludingTypeName: excludingTypeName)
            case let .dynamicObject(typeName, _, _, _, objectTypes, _, _, uuid, extraProperties):
                if options.mapping(for: typeName) != nil {
                    return mappedTypeImports(apiTypeName: typeName, currentPackage: currentPackage, excludingTypeName: excludingTypeName)
                }
                var imports = declaredTypeImport(typeName: typeName, uuid: uuid, currentPackage: currentPackage, excludingTypeName: excludingTypeName)
                imports.formUnion(
                    objectTypes
                        .map { localTypeImports(for: $0.objectType, currentPackage: currentPackage, excludingTypeName: excludingTypeName) }
                        .reduce(Set<String>()) { $0.union($1) },
                )
                imports.formUnion(
                    extraProperties
                        .map { localTypeImports(for: $0.dataType, currentPackage: currentPackage, excludingTypeName: excludingTypeName) }
                        .reduce(Set<String>()) { $0.union($1) },
                )
                return imports
            default:
                return []
        }
    }

    private func localTypeImports(for dataType: ApiParameter.DataType, currentPackage: String, excludingTypeName: String? = nil) -> Set<String> {
        switch dataType {
            case let .stringEnumValue(type, _),
                 let .stringEnumArray(type, _),
                 let .intEnumValue(type, _),
                 let .intEnumArray(type, _):
                localTypeImports(for: type, currentPackage: currentPackage, excludingTypeName: excludingTypeName)
            default:
                []
        }
    }

    private func mappedTypeImports(apiTypeName: String, currentPackage: String, excludingTypeName: String?) -> Set<String> {
        guard let mapping = options.mapping(for: apiTypeName) else {
            return []
        }
        if !mapping.imports.isEmpty {
            return Set(mapping.imports)
        }
        guard apiTypeName != excludingTypeName,
              defaultRuntimeMappedTypeNames.contains(apiTypeName),
              currentPackage != options.runtimePackage else {
            return []
        }
        return ["\(options.runtimePackage).\(mapping.kotlinType)"]
    }

    private func declaredTypeImport(typeName: String, uuid: UUID, currentPackage: String, excludingTypeName: String?) -> Set<String> {
        guard typeName != excludingTypeName,
              let packageName = declaredTypePackagesByID[uuid],
              packageName != currentPackage else {
            return []
        }
        return ["\(packageName).\(typeName.kotlinTypeName)"]
    }

    private func makeDeclaredTypePackagesByID() -> [UUID: String] {
        var packages: [UUID: String] = [:]
        func register(_ dataTypes: [ApiTypeSchema], packageName: String) {
            for dataType in dataTypes {
                if let typeName = dataType.typeName,
                   options.mapping(for: typeName) != nil {
                    continue
                }
                if let uuid = dataType.declaredKotlinTypeID {
                    packages[uuid] = packages[uuid] ?? packageName
                }
            }
        }

        register(package.commonReferences + package.references, packageName: options.basePackage)
        for module in package.referencedModules + package.modules {
            let modulePackage = packageName(module: module)
            register(module.references, packageName: "\(modulePackage).shared")
            for definition in module.definitions {
                register(definition.referencedTypes + definition.operationDeclaredTypes, packageName: "\(packageName(module: module, definition: definition)).models")
            }
        }
        return packages
    }

    private var topLevelModelTypeIDs: Set<UUID> {
        Set(declaredTypePackagesByID.keys)
    }

    private var defaultRuntimeMappedTypeNames: Set<String> {
        ["DateInterval", "LocalizedData", "PagedResults", "PatchableValue"]
    }

    private func unresolvedExternalTypeNames() -> [String] {
        let allTypes = package.references
            + package.modules.flatMap(\.allKotlinAndroidUsedDataTypes)
        return Set(allTypes.flatMap { $0.externalTypeNames(options: options) }).sorted()
    }

    private func allOperations() -> [ApiOperation] {
        package.modules
            .flatMap(\.definitions)
            .flatMap(\.operations)
    }
}

private extension KotlinAndroidEditorConfigEmitter {
    func fileWithManagedHeader() -> KotlinAndroidGeneratedTextFile {
        KotlinAndroidGeneratedTextFile(relativePath: ".editorconfig", contents: "# Generated code. Do not edit.\n\(render())")
    }
}

private extension String {
    var packagePath: String {
        replacingOccurrences(of: ".", with: "/")
    }

    var isValidKotlinAndroidPackage: Bool {
        let segments = split(separator: ".", omittingEmptySubsequences: false).map(String.init)
        return !segments.isEmpty && segments.allSatisfy { segment in
            guard !segment.isKotlinHardKeyword, let first = segment.first, first.isLetter || first == "_" else {
                return false
            }
            return segment.allSatisfy { $0.isLetter || $0.isNumber || $0 == "_" }
        }
    }

    var isValidKotlinAndroidImport: Bool {
        let importAndAlias = components(separatedBy: " as ")
        guard importAndAlias.count <= 2 else {
            return false
        }
        if importAndAlias.count == 2 {
            guard importAndAlias[1].isValidKotlinAndroidIdentifierSegment else {
                return false
            }
        }

        var segments = importAndAlias[0].split(separator: ".", omittingEmptySubsequences: false).map(String.init)
        if segments.last == "*" {
            segments.removeLast()
        }
        return segments.count > 1 && segments.allSatisfy(\.isValidKotlinAndroidIdentifierSegment)
    }

    var isValidKotlinAndroidIdentifierSegment: Bool {
        guard let first, first.isLetter || first == "_" else {
            return false
        }
        return allSatisfy { $0.isLetter || $0.isNumber || $0 == "_" }
    }

    var isValidGradleModuleName: Bool {
        guard let first, first.isLetter || first.isNumber || first == "_" else {
            return false
        }
        return allSatisfy { $0.isLetter || $0.isNumber || $0 == "_" || $0 == "-" }
    }
}

private extension Int {
    var isHttpBodylessStatus: Bool {
        (100 ..< 200).contains(self) || self == 204 || self == 205 || self == 304
    }
}

private extension ApiModule {
    var allKotlinAndroidUsedDataTypes: [ApiTypeSchema] {
        references + definitions.flatMap(\.allKotlinAndroidUsedDataTypes)
    }

    var allKotlinAndroidDataTypes: [ApiTypeSchema] {
        references + definitions.flatMap(\.allKotlinAndroidDataTypes)
    }
}

private extension ApiService {
    var allKotlinAndroidUsedDataTypes: [ApiTypeSchema] {
        referencedTypes + operations.flatMap(\.usedKotlinAndroidDataTypes)
    }

    var allKotlinAndroidDataTypes: [ApiTypeSchema] {
        referencedTypes + operationDeclaredTypes
    }

    var operationDeclaredTypes: [ApiTypeSchema] {
        operations.flatMap(\.declaredKotlinAndroidDataTypes)
    }
}

private extension ApiOperation {
    var usedKotlinAndroidDataTypes: [ApiTypeSchema] {
        [request.dataType].compactMap(\.self) + response.dataTypes
            + parameters.flatMap(\.usedKotlinAndroidDataTypes)
    }

    var declaredKotlinAndroidDataTypes: [ApiTypeSchema] {
        ([request.dataType].compactMap(\.self) + response.dataTypes).flatMap(\.declaredKotlinAndroidDataTypes)
            + parameters.flatMap(\.declaredKotlinAndroidDataTypes)
    }
}

private extension ApiRequestBody {
    var hasKotlinAndroidBody: Bool {
        switch self {
            case .none:
                false
            case let .json(type):
                type != nil
            case .binary,
                 .file,
                 .multiPart:
                true
        }
    }
}

private extension ApiParameter {
    var usedKotlinAndroidDataTypes: [ApiTypeSchema] {
        switch dataType {
            case let .stringEnumValue(type, _),
                 let .stringEnumArray(type, _),
                 let .intEnumValue(type, _),
                 let .intEnumArray(type, _):
                [type]
            default:
                []
        }
    }

    var declaredKotlinAndroidDataTypes: [ApiTypeSchema] {
        switch dataType {
            case let .stringEnumValue(type, _),
                 let .stringEnumArray(type, _),
                 let .intEnumValue(type, _),
                 let .intEnumArray(type, _):
                type.declaredKotlinAndroidDataTypes
            default:
                []
        }
    }
}

private extension ApiTypeSchema {
    var isKotlinAndroidReferenceable: Bool {
        switch self {
            case .object,
                 .stringEnum,
                 .intEnum,
                 .dynamicObject:
                true
            default:
                false
        }
    }

    var declaredKotlinAndroidDataTypes: [ApiTypeSchema] {
        switch self {
            case .object,
                 .stringEnum,
                 .intEnum,
                 .dynamicObject:
                [self]
            case let .array(type),
                 let .keyedByString(type, _):
                type.declaredKotlinAndroidDataTypes
            case let .reference(_, _, _, _, dataType):
                dataType?.declaredKotlinAndroidDataTypes ?? []
            case let .genericReference(_, types):
                types.flatMap(\.declaredKotlinAndroidDataTypes)
            default:
                []
        }
    }

    var needsKotlinAndroidIdentifiableImport: Bool {
        switch self {
            case let .object(_, properties, protocols, _, _, _):
                let fields = properties.filter(\.publishedAsField)
                return protocols.contains("Identifiable")
                    && fields.contains { $0.propertyName.kotlinPropertyName == "id" }
                    || fields.contains { $0.dataType.needsKotlinAndroidIdentifiableImport }
            case let .dynamicObject(_, _, _, _, objectTypes, _, _, _, _):
                return objectTypes.allSatisfy(\.objectType.supportsKotlinAndroidDynamicObjectIdentifiable)
                    || objectTypes.contains { $0.objectType.needsKotlinAndroidIdentifiableImport }
            case .stringEnum,
                 .intEnum:
                return true
            default:
                return false
        }
    }

    private var supportsKotlinAndroidDynamicObjectIdentifiable: Bool {
        switch self {
            case let .object(_, _, protocols, _, _, _):
                protocols.contains("Identifiable")
            case let .reference(_, _, _, _, dataType):
                dataType?.supportsKotlinAndroidDynamicObjectIdentifiable ?? false
            case .stringEnum,
                 .intEnum:
                true
            default:
                false
        }
    }

    func externalTypeNames(options: KotlinAndroidGeneratorOptions) -> [String] {
        switch self {
            case let .reference(typeName, _, _, _, dataType):
                if options.mapping(for: typeName) != nil {
                    return []
                }
                if let dataType {
                    return dataType.externalTypeNames(options: options)
                }
                return [typeName]
            case let .genericReference(typeName, types):
                let current = options.mapping(for: typeName) == nil ? [typeName] : []
                return current + types.flatMap { $0.externalTypeNames(options: options) }
            case let .array(type),
                 let .keyedByString(type, _):
                return type.externalTypeNames(options: options)
            case let .object(typeName, properties, _, _, _, _):
                if options.mapping(for: typeName) != nil {
                    return []
                }
                return properties
                    .filter(\.publishedAsField)
                    .flatMap { $0.dataType.externalTypeNames(options: options) }
            case let .dynamicObject(typeName, _, _, _, objectTypes, _, _, _, extraProperties):
                if options.mapping(for: typeName) != nil {
                    return []
                }
                return objectTypes.flatMap { $0.objectType.externalTypeNames(options: options) }
                    + extraProperties
                    .flatMap { $0.dataType.externalTypeNames(options: options) }
            default:
                return []
        }
    }
}
