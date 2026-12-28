import Foundation
import GeneratorBuilder
import GeneratorModels
import KotlinSupport

/// Why ``KotlinSpringBootApiPackageGenerator`` can't generate a package.
///
/// Problems that apply to every target are reported as `ApiValidationError` instead.
public enum KotlinSpringBootGeneratorError: Error, LocalizedError, Equatable {
    /// The base package isn't a dot-separated list of identifiers.
    case invalidBasePackage(String)
    /// The application name of a standalone project isn't an identifier.
    case invalidApplicationName(String)
    /// The Gradle project name of a standalone project is empty or contains `/`, `:` or `..`.
    case invalidProjectName(String)
    /// The API package would produce code that can't compile, such as duplicate names or paths, or a shared reference that
    /// isn't a model. The reason says which.
    case invalidPackage(reason: String)
    /// An external or generic type has no entry in ``KotlinSpringBootGeneratorOptions/typeMappings``.
    case unresolvedExternalType(String)
    /// An operation can't be generated, for example because of a parameter name collision, a Spring wildcard in its path, or a
    /// response body that no acceptable status can carry.
    case invalidOperation(operationName: String, reason: String)

    /// A message describing the problem.
    public var errorDescription: String? {
        switch self {
            case let .invalidBasePackage(value):
                "Invalid Kotlin Spring Boot base package: \(value). Use identifiers that are not Kotlin keywords, separated by dots"
            case let .invalidApplicationName(value):
                "Invalid Kotlin Spring Boot application name: \(value)"
            case let .invalidProjectName(value):
                "Invalid Kotlin Spring Boot Gradle project name: \(value)"
            case let .invalidPackage(reason):
                "Invalid Kotlin Spring Boot package: \(reason)"
            case let .unresolvedExternalType(value):
                "Missing Kotlin Spring Boot type mapping for external type: \(value)"
            case let .invalidOperation(operationName, reason):
                "Kotlin Spring Boot operation \(operationName) \(reason)"
        }
    }
}

/// Generates Kotlin Spring Boot server code for an `ApiPackage`.
///
/// The output has model files, a request type, service interface and controller for each API definition, event and message
/// types for streaming operations and, depending on the options, the runtime, the application class and a Gradle project.
/// Backend-only operations are included. Operations with absolute or runtime paths get no route.
public struct KotlinSpringBootApiPackageGenerator {
    /// The package being generated, with each API major's operations in their own module copies.
    public let package: ApiPackage
    /// The generator options.
    public let options: KotlinSpringBootGeneratorOptions

    /// The package and options are immutable; build lookup tables once, not per reference.
    private var declaredTypePackagesByID: [UUID: String] = [:]
    /// The full name of each type that only exists nested in a model, such as `com.example.models.Project.Status`.
    private var inlineTypesByID: [UUID: String] = [:]
    private var declaredTypePackagesByName: [String: String] = [:]
    private var knownSpringBootDataTypesByName: [String: ApiTypeSchema] = [:]

    /// Serves every API major side by side, each under its own path prefix; see `ApiPackage.allMajors(pathPrefix:)`.
    public init(package: ApiPackage, options: KotlinSpringBootGeneratorOptions = .init()) {
        self.package = package.allMajors()
        self.options = options
        (declaredTypePackagesByID, inlineTypesByID) = makeDeclaredTypeIndex()
        declaredTypePackagesByName = makeDeclaredTypePackagesByName()
        knownSpringBootDataTypesByName = makeKnownSpringBootDataTypesByName()
    }

    /// Generates the files and writes them under the package's `targetDirUrl`.
    ///
    /// With ``KotlinSpringBootGeneratedFileOverwritePolicy/replaceManagedFiles``, it then deletes generated `.kt` files in the
    /// base package directory and its subdirectories that this run didn't produce. In an existing project, it keeps the
    /// application class that a standalone project generated.
    ///
    /// - Throws: Whatever ``generatedFiles()`` throws, ``KotlinSpringBootGeneratedTextFileError`` or a file system error. Files
    ///   are written one at a time, so a failure can leave some of them written.
    public func write() throws {
        let files = try generatedFiles()
        for file in files {
            try file.write(to: package.targetDirUrl, overwritePolicy: options.overwritePolicy)
        }
        if options.overwritePolicy == .replaceManagedFiles {
            // Only this server's base package: another generator may share the source root.
            try GeneratedFiles.removeStale(
                in: sourcePath(packageName: options.basePackage),
                of: package.targetDirUrl,
                generator: .springBoot,
                keeping: files.map(\.relativePath),
                where: { path, contents in
                    // An application that moved from the standalone layout may still start through its generated entry point.
                    path.hasSuffix(".kt") && !(options.layout == .existingProject && contents.contains("\n@SpringBootApplication\n"))
                },
            )
        }
    }

    /// Validates the package and returns the files without writing anything.
    ///
    /// No model files are written for types that referenced modules or common references supply.
    ///
    /// - Returns: The files, with paths relative to the output directory.
    /// - Throws: ``KotlinSpringBootGeneratorError``, or `ApiValidationError` if the package breaks a rule shared by all targets.
    public func generatedFiles() throws -> [KotlinSpringBootGeneratedTextFile] {
        try validate()

        var files = options.layout == .standaloneProject ? gradleFiles() : []
        let sourceBasePath = sourcePath(packageName: options.basePackage)
        var generatedModelIDs: Set<UUID> = []
        let excludedNestedTypeIDs = topLevelModelTypeIDs
        let suppliedTypeIDs = commonReferenceTypeIDs.union(referencedModuleTypeIDs)

        func appendModelFile(sourceBasePath: String, packageName: String, dataType: ApiTypeSchema) {
            if let uuid = dataType.declaredKotlinSpringBootTypeID,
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
            if let uuid = dataType.declaredKotlinSpringBootTypeID {
                generatedModelIDs.insert(uuid)
            }
            files.append(file)
        }

        if options.layout == .standaloneProject, options.generateApplication {
            files.append(applicationFile(sourceBasePath: sourceBasePath))
        }
        if options.generateRuntime {
            files.append(KotlinSpringBootRuntimeEmitter().file(packageName: options.basePackage))
            if hasMessageChannels {
                files.append(KotlinSpringBootMessageChannelRuntimeEmitter().file(packageName: options.basePackage))
            }
        }

        for dataType in package.references {
            appendModelFile(
                sourceBasePath: sourceBasePath, packageName: options.basePackage, dataType: dataType,
            )
        }

        for module in package.modules {
            let modulePackage = packageName(module: module)
            for dataType in module.references {
                appendModelFile(
                    sourceBasePath: sourcePath(packageName: "\(modulePackage).shared"),
                    packageName: "\(modulePackage).shared",
                    dataType: dataType,
                )
            }

            for definition in module.definitions {
                let definitionPackage = packageName(module: module, definition: definition)
                let modelPackage = "\(definitionPackage).models"
                for dataType in definition.referencedTypes + definition.springBootOperationDeclaredTypes {
                    appendModelFile(
                        sourceBasePath: sourcePath(packageName: modelPackage),
                        packageName: modelPackage,
                        dataType: dataType,
                    )
                }

                let emitter = KotlinSpringBootOperationEmitter(
                    module: module,
                    definition: definition,
                    options: options,
                    packageName: definitionPackage,
                )
                files.append(contentsOf: emitter.requestFiles())
                files.append(contentsOf: emitter.eventFiles())
                files.append(contentsOf: emitter.messageFiles())
                files.append(emitter.serviceFile())
                files.append(emitter.controllerFile())
            }
        }

        try validateGeneratedFilePaths(files)
        return try resolveNames(files)
    }

    /// Writes the names of the contract's types, now that it is known which names each file uses.
    private func resolveNames(_ files: [KotlinSpringBootGeneratedTextFile]) throws -> [KotlinSpringBootGeneratedTextFile] {
        let resolver = KotlinNameResolver(
            packagesByID: declaredTypePackagesByID,
            inlineTypesByID: inlineTypesByID,
            packagesByName: declaredTypePackagesByName,
            mappings: options.typeMappings.map { KotlinTypeMapping(apiTypeName: $0.apiTypeName, kotlinType: $0.kotlinType, imports: $0.imports) },
            runtimePackage: options.basePackage,
        )
        do {
            return try zip(files, resolver.resolve(files.map(\.contents))).map { KotlinSpringBootGeneratedTextFile(relativePath: $0.relativePath, contents: $1) }
        } catch {
            throw KotlinSpringBootGeneratorError.invalidPackage(reason: error.reason)
        }
    }

    private func validate() throws {
        try package.validateContract()
        guard options.basePackage.isValidKotlinPackage else {
            throw KotlinSpringBootGeneratorError.invalidBasePackage(options.basePackage)
        }
        guard options.layout == .existingProject || options.applicationName.isValidKotlinSpringBootIdentifier else {
            throw KotlinSpringBootGeneratorError.invalidApplicationName(options.applicationName)
        }
        guard options.layout == .existingProject || options.gradle.projectName.isValidKotlinSpringBootProjectName else {
            throw KotlinSpringBootGeneratorError.invalidProjectName(options.gradle.projectName)
        }
        try validateGeneratedNames()
        try validateGeneratedDataTypes()
        for module in package.modules {
            for definition in module.definitions {
                for operation in definition.springBootRoutableOperations {
                    try validate(operation: operation)
                    try validateEventNames(operation, moduleName: module.name, definitionName: definition.name)
                    try validateMessageNames(operation, moduleName: module.name, definitionName: definition.name)
                }
            }
        }
        for typeName in unresolvedExternalTypeNames() {
            throw KotlinSpringBootGeneratorError.unresolvedExternalType(typeName)
        }
    }

    private func validateGeneratedNames() throws {
        try validateUnique(
            aggregateModules.map { packageName(module: $0) },
            reason: "has duplicate module package names",
        )

        for module in aggregateModules {
            try validateUnique(
                module.definitions.map { $0.kotlinSpringBootServiceTypeName(moduleName: module.name) },
                reason: "module \(module.name) has duplicate service type names",
            )
            try validateUnique(
                module.definitions.map { $0.kotlinSpringBootControllerTypeName(moduleName: module.name) },
                reason: "module \(module.name) has duplicate controller type names",
            )
            try validateUnique(
                module.definitions.map { packageName(module: module, definition: $0) },
                reason: "module \(module.name) has duplicate definition package names",
            )
        }
        if let reason = aggregateModules.kotlinServiceNameClash(typeName: { $1.kotlinSpringBootServiceTypeName(moduleName: $0.name) }) {
            throw KotlinSpringBootGeneratorError.invalidPackage(reason: reason)
        }

        for module in package.modules {
            for definition in module.definitions {
                let operations = definition.springBootRoutableOperations
                try validateUnique(
                    operations.map {
                        $0.kotlinSpringBootRequestTypeName(
                            moduleName: module.name, definitionName: definition.name,
                        )
                    },
                    reason: "definition \(definition.name) has duplicate request type names",
                )
                try validateUnique(
                    operations.map(\.kotlinSpringBootMethodName),
                    reason: "definition \(definition.name) has duplicate method names",
                )
            }
        }
    }

    private func validateGeneratedDataTypes() throws {
        var visitedTypeIDs: Set<UUID> = []
        let packageReferences = package.commonReferences + package.references
        guard packageReferences.allSatisfy(\.isKotlinSpringBootReferenceable) else {
            let invalidTypes = packageReferences
                .filter { !$0.isKotlinSpringBootReferenceable }
                .map(springBootValidationTypeName)
            throw KotlinSpringBootGeneratorError.invalidPackage(reason: "package references are not all referenceable: \(invalidTypes)")
        }
        for module in package.modules {
            guard module.references.allSatisfy(\.isKotlinSpringBootReferenceable) else {
                let invalidTypes = module.references
                    .filter { !$0.isKotlinSpringBootReferenceable }
                    .map(springBootValidationTypeName)
                throw KotlinSpringBootGeneratorError.invalidPackage(
                    reason: "module \(module.name) references are not all referenceable: \(invalidTypes)",
                )
            }
            for definition in module.definitions {
                guard definition.referencedTypes.allSatisfy(\.isKotlinSpringBootReferenceable) else {
                    let invalidTypes = definition.referencedTypes
                        .filter { !$0.isKotlinSpringBootReferenceable }
                        .map(springBootValidationTypeName)
                    throw KotlinSpringBootGeneratorError.invalidPackage(
                        reason: "definition \(definition.name) references are not all referenceable: \(invalidTypes)",
                    )
                }
            }
        }
        for dataType in packageReferences + package.modules.flatMap(\.allSpringBootDataTypes) {
            try validateGeneratedDataType(dataType, visitedTypeIDs: &visitedTypeIDs)
        }
    }

    private func validateGeneratedDataType(_ dataType: ApiTypeSchema, visitedTypeIDs: inout Set<UUID>) throws {
        if let typeName = dataType.typeName,
           options.mapping(for: typeName) != nil {
            return
        }
        if let uuid = dataType.declaredKotlinSpringBootTypeID,
           !visitedTypeIDs.insert(uuid).inserted {
            return
        }

        switch dataType {
            case let .object(typeName, properties, _, _, _, _):
                let fields = properties.filter(\.publishedAsField)
                try validateUnique(
                    properties.map(\.propertyName.kotlinSpringBootPropertyName),
                    reason: "model \(typeName) has duplicate property names",
                )
                try validateUnique(
                    dataType.kotlinNestedTypes { declaredTypePackagesByID[$0] != nil || options.mapping(for: $1) != nil }.compactMap(\.typeName?.kotlinSpringBootTypeName),
                    reason: "model \(typeName) has different inline types with the same name",
                )
                try fields.forEach { try validateGeneratedDataType($0.dataType, visitedTypeIDs: &visitedTypeIDs) }

            case let .stringEnum(typeName, values, _, _, supportGarbage):
                let caseNames = values.map(\.name.kotlinSpringBootEnumCaseName) + (supportGarbage ? ["Garbage"] : [])
                try validateUnique(caseNames, reason: "enum \(typeName) has duplicate case names")

            case let .intEnum(typeName, values, _, _):
                let caseNames = values.map { value in
                    if let name = value.name, !name.isEmpty {
                        return name.kotlinSpringBootEnumCaseName
                    }
                    return value.rawValue.kotlinEnumCaseName
                }
                try validateUnique(caseNames, reason: "enum \(typeName) has duplicate case names")

            case let .dynamicObject(
                typeName, objectTypePropertyName, objectDataPropertyName, alternateObjectDataPropertyName, objectTypes, supportGarbage, _, _, extraProperties,
            ):
                let typeNames = objectTypes.map(\.objectTypeName.kotlinNestedTypeName) + (supportGarbage ? ["Garbage"] : [])
                try validateUnique(typeNames, reason: "dynamic object \(typeName) has duplicate subtype names")
                let inlineTypes = dataType.kotlinNestedTypes { declaredTypePackagesByID[$0] != nil || options.mapping(for: $1) != nil }
                try validateUnique(
                    typeNames + inlineTypes.compactMap(\.typeName?.kotlinSpringBootTypeName),
                    reason: "dynamic object \(typeName) has inline types with the name of a variant or of each other",
                )
                let extraFields = extraProperties
                let payloadFields = ["payload"] + extraProperties.map(\.propertyName.kotlinSpringBootPropertyName)
                try validateUnique(payloadFields, reason: "dynamic object \(typeName) has duplicate payload property names")
                let reservedRawNames = [objectTypePropertyName, objectDataPropertyName, alternateObjectDataPropertyName]
                let reservedPropertyNames = Set(reservedRawNames.map(\.kotlinSpringBootPropertyName))
                let reservedExtraPropertyNames = Set(extraProperties.map(\.propertyName.kotlinSpringBootPropertyName)).intersection(reservedPropertyNames)
                guard reservedExtraPropertyNames.isEmpty else {
                    throw KotlinSpringBootGeneratorError.invalidPackage(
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

    private func validateGeneratedFilePaths(_ files: [KotlinSpringBootGeneratedTextFile]) throws {
        let paths = GeneratedFiles.collidingPaths(files.map(\.relativePath))
        guard paths.isEmpty else {
            throw KotlinSpringBootGeneratorError.invalidPackage(reason: "has duplicate generated file paths, ignoring case: \(paths)")
        }
    }

    private func validateUnique(_ values: [some Comparable & Hashable], reason: String) throws {
        let duplicates = duplicateValues(values)
        guard duplicates.isEmpty else {
            throw KotlinSpringBootGeneratorError.invalidPackage(reason: "\(reason): \(duplicates.sorted())")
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
        try validateParameters(operation)
        try validateAcceptableStatuses(operation)
        try validateGeneratedRequestMemberCollisions(operation)
        try validateMultipartParts(operation)

        guard case let .relative(path) = operation.path else {
            return
        }
        try validateNoSpringWildcardPathComponents(path: path, operation: operation)
    }

    private func validateParameters(_ operation: ApiOperation) throws {
        let parameters = operation.expandedParameters
        let propertyNames = parameters.map(\.propertyName.kotlinSpringBootPropertyName)
        guard Set(propertyNames).count == propertyNames.count else {
            throw invalidOperation(operation, "has duplicate parameter property names")
        }
        let controllerParameterCollisions = Set(propertyNames).intersection(springBootGeneratedControllerParameterNames(operation))
        guard controllerParameterCollisions.isEmpty else {
            throw invalidOperation(
                operation,
                "has parameter names that collide with generated controller parameters: \(controllerParameterCollisions.sorted())",
            )
        }
    }

    private func validateAcceptableStatuses(_ operation: ApiOperation) throws {

        if case .json(nil) = operation.response {
            throw invalidOperation(operation, "has a typed response without a data type")
        }

        if operation.response.dataType != nil {
            let statusesWithBody = operation.acceptableStatuses.filter { !$0.isHttpBodylessStatus }
            guard !statusesWithBody.isEmpty else {
                throw invalidOperation(
                    operation,
                    "has a typed response but no acceptable status can carry a response body",
                )
            }
        }
    }

    private func validateGeneratedRequestMemberCollisions(_ operation: ApiOperation) throws {
        let parameterNames = Set(operation.expandedParameters.map(\.propertyName.kotlinSpringBootPropertyName))
        let collisions = parameterNames.intersection(springBootGeneratedRequestMemberNames(operation))
        guard collisions.isEmpty else {
            throw invalidOperation(
                operation,
                "has parameter names that collide with generated request members: \(collisions.sorted())",
            )
        }
    }

    /// Event classes are nested in the operation's event interface, so none of them can have its name.
    private func validateEventNames(_ operation: ApiOperation, moduleName: String, definitionName: String) throws {
        let collisions = Set((operation.response.eventStream?.events ?? []).map(\.kotlinSpringBootTypeName))
            .intersection([operation.kotlinSpringBootEventTypeName(moduleName: moduleName, definitionName: definitionName)])
        guard collisions.isEmpty else {
            throw invalidOperation(operation, "has event names that generated types already have: \(collisions.sorted())")
        }
    }

    /// Message classes are nested in the operation's client or server message interface, so none of them can have its name.
    private func validateMessageNames(_ operation: ApiOperation, moduleName: String, definitionName: String) throws {
        let channel = operation.response.messageChannel
        let names = ((channel?.clientMessages ?? []) + (channel?.serverMessages ?? [])).map(\.kotlinSpringBootTypeName)
        let collisions = Set(names).intersection([
            operation.kotlinSpringBootClientMessageTypeName(moduleName: moduleName, definitionName: definitionName),
            operation.kotlinSpringBootServerMessageTypeName(moduleName: moduleName, definitionName: definitionName)
        ])
        guard collisions.isEmpty else {
            throw invalidOperation(operation, "has message names that generated types already have: \(collisions.sorted())")
        }
    }

    private func validateMultipartParts(_ operation: ApiOperation) throws {
        guard case let .multiPart(parts) = operation.request else {
            return
        }
        let parameterNames = parts.map(\.kotlinSpringBootPropertyName)
        guard Set(parameterNames).count == parameterNames.count else {
            throw invalidOperation(operation, "has multipart part names that generate duplicate parameters")
        }
        let controllerParameterCollisions = Set(parameterNames).intersection(springBootGeneratedControllerParameterNames(operation))
        guard controllerParameterCollisions.isEmpty else {
            throw invalidOperation(
                operation,
                "has multipart part names that collide with generated controller parameters: \(controllerParameterCollisions.sorted())",
            )
        }
        let operationParameterNames = Set(operation.expandedParameters.map(\.propertyName.kotlinSpringBootPropertyName))
        let collisions = Set(parameterNames).intersection(operationParameterNames)
        guard collisions.isEmpty else {
            throw invalidOperation(
                operation,
                "has multipart part names that collide with generated parameters: \(collisions.sorted())",
            )
        }
    }

    private func springBootGeneratedRequestMemberNames(_ operation: ApiOperation) -> Set<String> {
        var names: Set<String> = operation.request.hasSpringBootBody ? ["body"] : []
        if operation.response.eventStream?.resumable == true {
            names.insert("lastEventId")
        }
        return names
    }

    private func springBootGeneratedControllerParameterNames(_ operation: ApiOperation) -> Set<String> {
        operation.response.eventStream?.resumable == true ? ["servletRequest", "lastEventId"] : ["servletRequest"]
    }

    private func validateNoSpringWildcardPathComponents(path: String, operation: ApiOperation) throws {
        let pathComponent = path[pathComponentRange(inRelativePath: path)]
        let components = pathComponent.split(separator: "/").map(String.init)
        guard !components.contains("*"), !components.contains("**") else {
            throw invalidOperation(operation, "has Spring wildcard path components")
        }
    }

    private func pathComponentRange(inRelativePath path: String) -> Range<String.Index> {
        let end = firstPathBoundary(in: path, from: path.startIndex)
        return path.startIndex ..< end
    }

    private func firstPathBoundary(in path: String, from start: String.Index) -> String.Index {
        let queryIndex = path[start...].firstIndex(of: "?")
        let fragmentIndex = path[start...].firstIndex(of: "#")
        return [queryIndex, fragmentIndex].compactMap(\.self).min() ?? path.endIndex
    }

    private func invalidOperation(
        _ operation: ApiOperation,
        _ reason: String,
    ) -> KotlinSpringBootGeneratorError {
        .invalidOperation(operationName: operation.name, reason: reason)
    }

    private var hasMessageChannels: Bool {
        package.modules.contains { module in
            module.definitions.contains { definition in
                definition.springBootRoutableOperations.contains { $0.response.messageChannel != nil }
            }
        }
    }

    private func gradleFiles() -> [KotlinSpringBootGeneratedTextFile] {
        let gradle = options.gradle
        let webSocketDependency = hasMessageChannels ? "\n    implementation(libs.spring.boot.starter.websocket)" : ""
        let webSocketLibrary = hasMessageChannels
            ? "\nspring-boot-starter-websocket = { module = \"org.springframework.boot:spring-boot-starter-websocket\" }"
            : ""
        return [
            KotlinSpringBootGeneratedTextFile(
                relativePath: "settings.gradle.kts",
                contents: managed(
                    """
                    pluginManagement {
                        repositories {
                            mavenCentral()
                            gradlePluginPortal()
                        }
                    }

                    dependencyResolutionManagement {
                        repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
                        repositories {
                            mavenCentral()
                        }
                    }

                    rootProject.name = \(gradle.projectName.kotlinSpringBootStringLiteral)
                    """,
                ),
            ),
            KotlinSpringBootGeneratedTextFile(
                relativePath: "build.gradle.kts",
                contents: managed(
                    """
                    import org.springframework.boot.gradle.plugin.SpringBootPlugin

                    plugins {
                        alias(libs.plugins.spring.boot)
                        alias(libs.plugins.kotlin.jvm)
                        alias(libs.plugins.kotlin.plugin.spring)
                        alias(libs.plugins.kotlin.plugin.serialization)
                        alias(libs.plugins.ktlint)
                    }

                    group = \(gradle.group.kotlinSpringBootStringLiteral)
                    version = \(gradle.version.kotlinSpringBootStringLiteral)

                    kotlin {
                        jvmToolchain(\(gradle.jvmToolchain))

                        compilerOptions {
                            optIn.add("kotlin.time.ExperimentalTime")
                        }
                    }

                    dependencies {
                        implementation(platform(SpringBootPlugin.BOM_COORDINATES))
                        implementation(libs.spring.boot.starter.web)\(webSocketDependency)
                        implementation(libs.kotlin.reflect)
                        implementation(libs.kotlinx.datetime)
                        implementation(libs.kotlinx.coroutines.reactor)
                        implementation(libs.kotlinx.serialization.json)
                        testImplementation(libs.spring.boot.starter.test)
                    }

                    tasks.withType<Test> {
                        useJUnitPlatform()
                    }

                    ktlint {
                        version.set(\(gradle.ktlintVersion.kotlinSpringBootStringLiteral))
                        filter {
                            exclude("src/**")
                        }
                    }

                    val generatedSourceSetKtlintTasks =
                        tasks.matching { task ->
                            task.name.contains("SourceSet") && task.name.contains("ktlint", ignoreCase = true)
                        }
                    generatedSourceSetKtlintTasks.configureEach {
                        enabled = false
                    }
                    """,
                ),
            ),
            KotlinSpringBootGeneratedTextFile(
                relativePath: "gradle/libs.versions.toml",
                contents: managed(
                    """
                    [versions]
                    springBoot = "\(gradle.springBootVersion)"
                    kotlin = "\(gradle.kotlinVersion)"
                    kotlinxSerialization = "\(gradle.kotlinxSerializationVersion)"
                    kotlinxDateTime = "\(gradle.kotlinxDateTimeVersion)"
                    ktlintGradle = "\(gradle.ktlintGradlePluginVersion)"

                    [libraries]
                    spring-boot-starter-web = { module = "org.springframework.boot:spring-boot-starter-web" }\(webSocketLibrary)
                    spring-boot-starter-test = { module = "org.springframework.boot:spring-boot-starter-test" }
                    kotlin-reflect = { module = "org.jetbrains.kotlin:kotlin-reflect", version.ref = "kotlin" }
                    kotlinx-datetime = { module = "org.jetbrains.kotlinx:kotlinx-datetime", version.ref = "kotlinxDateTime" }
                    kotlinx-coroutines-reactor = { module = "org.jetbrains.kotlinx:kotlinx-coroutines-reactor" }
                    kotlinx-serialization-json = { module = "org.jetbrains.kotlinx:kotlinx-serialization-json", version.ref = "kotlinxSerialization" }

                    [plugins]
                    spring-boot = { id = "org.springframework.boot", version.ref = "springBoot" }
                    kotlin-jvm = { id = "org.jetbrains.kotlin.jvm", version.ref = "kotlin" }
                    kotlin-plugin-spring = { id = "org.jetbrains.kotlin.plugin.spring", version.ref = "kotlin" }
                    kotlin-plugin-serialization = { id = "org.jetbrains.kotlin.plugin.serialization", version.ref = "kotlin" }
                    ktlint = { id = "org.jlleitschuh.gradle.ktlint", version.ref = "ktlintGradle" }
                    """, commentPrefix: "#",
                ),
            ),
            KotlinSpringBootGeneratedTextFile(
                relativePath: "gradle.properties",
                contents: managed(
                    """
                    org.gradle.jvmargs=-Xmx2g -Dfile.encoding=UTF-8
                    kotlin.code.style=official
                    """, commentPrefix: "#",
                ),
            ),
            editorConfigFile()
        ]
    }

    private func applicationFile(sourceBasePath: String) -> KotlinSpringBootGeneratedTextFile {
        let applicationTypeName = options.applicationName.kotlinSpringBootTypeName
        return KotlinSpringBootGeneratedTextFile(
            relativePath: "\(sourceBasePath)/\(applicationTypeName).kt",
            contents: KotlinSpringBootFileEmitter.render(
                packageName: options.basePackage,
                imports: [
                    "org.apache.tomcat.util.buf.EncodedSolidusHandling",
                    "org.springframework.boot.autoconfigure.SpringBootApplication",
                    "org.springframework.boot.runApplication",
                    "org.springframework.boot.tomcat.TomcatConnectorCustomizer",
                    "org.springframework.context.annotation.Bean"
                ],
                body: """
                @SpringBootApplication
                class \(applicationTypeName) {
                    /** Lets path parameters contain an encoded `/` or `\\`, which Tomcat refuses by default. */
                    @Bean
                    fun encodedSlashesInPaths() =
                        TomcatConnectorCustomizer { connector ->
                            connector.encodedSolidusHandling = EncodedSolidusHandling.PASS_THROUGH.value
                            connector.encodedReverseSolidusHandling = EncodedSolidusHandling.PASS_THROUGH.value
                        }
                }

                fun main(args: Array<String>) {
                    runApplication<\(applicationTypeName)>(*args) {
                        // Spring's own limits, 1 MB per file, refuse an ordinary photo. The application's configuration wins.
                        setDefaultProperties(
                            mapOf(
                                "spring.servlet.multipart.max-file-size" to "20MB",
                                "spring.servlet.multipart.max-request-size" to "20MB",
                            ),
                        )
                    }
                }
                """,
            ),
        )
    }

    private func modelFile(
        sourceBasePath: String,
        packageName: String,
        dataType: ApiTypeSchema,
        excludedNestedTypeIDs: Set<UUID>,
    ) -> KotlinSpringBootGeneratedTextFile? {
        guard let typeName = dataType.typeName,
              options.mapping(for: typeName) == nil else {
            return nil
        }
        let emitter = KotlinSpringBootModelEmitter(
            dataType: dataType,
            options: options,
            excludedNestedTypeIDs: excludedNestedTypeIDs,
        )
        guard let declaration = emitter.declaration else {
            return nil
        }
        var imports = emitter.imports
        if dataType.needsKotlinSpringBootIdentifiableImport, packageName != options.basePackage {
            imports.insert("\(options.basePackage).Identifiable")
        }
        let contents = KotlinSpringBootFileEmitter.render(
            packageName: packageName,
            imports: Array(imports),
            body: declaration,
        )
        return KotlinSpringBootGeneratedTextFile(
            relativePath: "\(sourceBasePath)/\(typeName.kotlinSpringBootTypeName).kt", contents: contents,
        )
    }

    private func sourcePath(packageName: String) -> String {
        "src/main/kotlin/\(packageName.kotlinSpringBootPackagePath)"
    }

    private func managed(_ content: String, commentPrefix: String = "//") -> String {
        "\(commentPrefix) Generated code. Do not edit.\n\(content)\n"
    }

    private func editorConfigFile() -> KotlinSpringBootGeneratedTextFile {
        KotlinSpringBootGeneratedTextFile(
            relativePath: ".editorconfig",
            contents: """
            # Generated code. Do not edit.
            root = true

            [*.{kt,kts}]
            indent_style = space
            indent_size = 4
            ktlint_code_style = \(options.gradle.ktlintCodeStyle.rawValue)
            """,
        )
    }

    private func packageName(module: ApiModule? = nil, definition: ApiService? = nil) -> String {
        var segments = [options.basePackage]
        if let module, !module.name.isEmpty {
            segments.append(module.name.kotlinSpringBootPackageSegment)
        }
        if let definition {
            segments.append(definition.name.kotlinSpringBootPackageSegment)
        }
        return segments.joined(separator: ".")
    }

    private func makeDeclaredTypeIndex() -> (packages: [UUID: String], inlineTypes: [UUID: String]) {
        var packages: [UUID: String] = [:]
        var inlineTypes: [UUID: String] = [:]
        func register(_ dataTypes: [ApiTypeSchema], packageName: String) {
            for dataType in dataTypes {
                if let typeName = dataType.typeName,
                   options.mapping(for: typeName) != nil {
                    continue
                }
                if let uuid = dataType.declaredKotlinSpringBootTypeID {
                    packages[uuid] = packages[uuid] ?? packageName
                }
                for type in dataType.inlineTypes {
                    inlineTypes[type.uuid] = inlineTypes[type.uuid]
                        ?? "\(packageName).\(type.path.map(\.kotlinSpringBootTypeName).joined(separator: "."))"
                }
            }
        }

        register(package.commonReferences + package.references, packageName: options.basePackage)
        for module in aggregateModules {
            let modulePackage = packageName(module: module)
            register(module.references, packageName: "\(modulePackage).shared")
            for definition in module.definitions {
                register(
                    definition.referencedTypes + definition.springBootOperationDeclaredTypes,
                    packageName: "\(packageName(module: module, definition: definition)).models",
                )
            }
        }
        return (packages, inlineTypes.filter { packages[$0.key] == nil })
    }

    private func makeDeclaredTypePackagesByName() -> [String: String] {
        var packages: [String: String] = [:]
        func register(_ dataTypes: [ApiTypeSchema], packageName: String) {
            for dataType in dataTypes {
                guard let typeName = dataType.typeName,
                      options.mapping(for: typeName) == nil else {
                    continue
                }
                packages[typeName] = packages[typeName] ?? packageName
            }
        }

        register(package.commonReferences + package.references, packageName: options.basePackage)
        for module in aggregateModules {
            let modulePackage = packageName(module: module)
            register(module.references, packageName: "\(modulePackage).shared")
            for definition in module.definitions {
                register(
                    definition.referencedTypes + definition.springBootOperationDeclaredTypes,
                    packageName: "\(packageName(module: module, definition: definition)).models",
                )
            }
        }
        return packages
    }

    private var topLevelModelTypeIDs: Set<UUID> {
        Set(declaredTypePackagesByID.keys)
    }

    private var commonReferenceTypeIDs: Set<UUID> {
        Set(package.commonReferences.compactMap(\.declaredKotlinSpringBootTypeID))
    }

    private var referencedModuleTypeIDs: Set<UUID> {
        Set(package.referencedModules.flatMap(\.allSpringBootDataTypes).compactMap(\.declaredKotlinSpringBootTypeID))
    }

    private func springBootValidationTypeName(_ dataType: ApiTypeSchema) -> String {
        switch dataType {
            case let .array(type):
                "[\(springBootValidationTypeName(type))]"
            case let .keyedByString(type, isOptional):
                "[String: \(springBootValidationTypeName(type))\(isOptional ? "?" : "")]"
            default:
                dataType.kotlinSpringBootTypeName(options: options).declaration
        }
    }

    private func unresolvedExternalTypeNames() -> [String] {
        let allTypes =
            package.references
                + package.modules.flatMap(\.allSpringBootUsedDataTypes)
        let externalTypeNames = Set(allTypes.flatMap { $0.externalSpringBootTypeNames(options: options) })
        return externalTypeNames.subtracting(knownSpringBootTypeNames).sorted()
    }

    private var knownSpringBootTypeNames: Set<String> {
        Set(knownSpringBootDataTypesByName.keys)
    }

    private func makeKnownSpringBootDataTypesByName() -> [String: ApiTypeSchema] {
        var dataTypes: [String: ApiTypeSchema] = [:]
        func register(_ values: [ApiTypeSchema]) {
            for dataType in values {
                guard let typeName = dataType.typeName else {
                    continue
                }
                dataTypes[typeName] = dataTypes[typeName] ?? dataType
            }
        }

        register(package.commonReferences + package.references)
        for module in aggregateModules {
            register(module.references)
            for definition in module.definitions {
                register(definition.referencedTypes + definition.springBootOperationDeclaredTypes)
            }
        }
        return dataTypes
    }

    private var aggregateModules: [ApiModule] {
        package.referencedModules + package.modules
    }
}

private extension ApiModule {
    var allSpringBootUsedDataTypes: [ApiTypeSchema] {
        references + definitions.flatMap(\.allSpringBootUsedDataTypes)
    }

    var allSpringBootDataTypes: [ApiTypeSchema] {
        references + definitions.flatMap(\.allSpringBootDataTypes)
    }
}

private extension ApiService {
    var allSpringBootUsedDataTypes: [ApiTypeSchema] {
        referencedTypes + springBootRoutableOperations.flatMap(\.usedSpringBootDataTypes)
    }

    var allSpringBootDataTypes: [ApiTypeSchema] {
        referencedTypes + springBootOperationDeclaredTypes
    }

    var springBootOperationDeclaredTypes: [ApiTypeSchema] {
        springBootRoutableOperations.flatMap(\.declaredSpringBootDataTypes)
    }

    var springBootRoutableOperations: [ApiOperation] {
        operations.filter(\.isSpringBootRoutable)
    }
}

private extension ApiOperation {
    var isSpringBootRoutable: Bool {
        switch path {
            case .relative:
                true
            case .absolute,
                 .runtime:
                false
        }
    }

    var usedSpringBootDataTypes: [ApiTypeSchema] {
        ([request.dataType].compactMap(\.self) + response.dataTypes)
            + parameters.flatMap(\.usedSpringBootDataTypes)
    }

    var declaredSpringBootDataTypes: [ApiTypeSchema] {
        ([request.dataType].compactMap(\.self) + response.dataTypes).flatMap(\.declaredSpringBootDataTypes)
            + parameters.flatMap(\.declaredSpringBootDataTypes)
    }
}

private extension ApiRequestBody {
    var hasSpringBootBody: Bool {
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

private extension Int {
    var isHttpBodylessStatus: Bool {
        (100 ..< 200).contains(self) || self == 204 || self == 205 || self == 304
    }
}

private extension ApiParameter {
    var usedSpringBootDataTypes: [ApiTypeSchema] {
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

    var declaredSpringBootDataTypes: [ApiTypeSchema] {
        switch dataType {
            case let .stringEnumValue(type, _),
                 let .stringEnumArray(type, _),
                 let .intEnumValue(type, _),
                 let .intEnumArray(type, _):
                type.declaredSpringBootDataTypes
            default:
                []
        }
    }
}

private extension ApiTypeSchema {
    var isKotlinSpringBootReferenceable: Bool {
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

    var declaredSpringBootDataTypes: [ApiTypeSchema] {
        switch self {
            case .object,
                 .stringEnum,
                 .intEnum,
                 .dynamicObject:
                [self]
            case let .array(type),
                 let .keyedByString(type, _):
                type.declaredSpringBootDataTypes
            case let .reference(_, _, _, _, dataType):
                dataType?.declaredSpringBootDataTypes ?? []
            case let .genericReference(_, types):
                types.flatMap(\.declaredSpringBootDataTypes)
            default:
                []
        }
    }

    var needsKotlinSpringBootIdentifiableImport: Bool {
        switch self {
            case let .object(_, properties, protocols, _, _, _):
                let fields = properties.filter(\.publishedAsField)
                return protocols.contains("Identifiable")
                    && fields.contains { $0.propertyName.kotlinSpringBootPropertyName == "id" }
                    || nestedDeclarations.contains(where: \.needsKotlinSpringBootIdentifiableImport)
            case let .dynamicObject(_, _, _, _, objectTypes, supportGarbage, _, _, extraProperties):
                return KotlinDynamicObjectIdentity(objectTypes: objectTypes, extraProperties: extraProperties, supportGarbage: supportGarbage) != nil
                    || nestedDeclarations.contains(where: \.needsKotlinSpringBootIdentifiableImport)
            case .stringEnum,
                 .intEnum:
                return true
            default:
                return false
        }
    }

    func externalSpringBootTypeNames(options: KotlinSpringBootGeneratorOptions)
        -> [String] {
        switch self {
            case let .reference(typeName, _, _, _, dataType):
                if options.mapping(for: typeName) != nil {
                    return []
                }
                if let dataType {
                    return dataType.externalSpringBootTypeNames(options: options)
                }
                return [typeName]
            case let .genericReference(typeName, types):
                let current = options.mapping(for: typeName) == nil ? [typeName] : []
                return current + types.flatMap { $0.externalSpringBootTypeNames(options: options) }
            case let .array(type),
                 let .keyedByString(type, _):
                return type.externalSpringBootTypeNames(options: options)
            case let .object(typeName, properties, _, _, _, _):
                if options.mapping(for: typeName) != nil {
                    return []
                }
                return properties.filter(\.publishedAsField).flatMap {
                    $0.dataType.externalSpringBootTypeNames(options: options)
                }
            case let .dynamicObject(typeName, _, _, _, objectTypes, _, _, _, extraProperties):
                if options.mapping(for: typeName) != nil {
                    return []
                }
                return objectTypes.flatMap { $0.objectType.externalSpringBootTypeNames(options: options) }
                    + extraProperties.flatMap {
                        $0.dataType.externalSpringBootTypeNames(options: options)
                    }
            default:
                return []
        }
    }
}
