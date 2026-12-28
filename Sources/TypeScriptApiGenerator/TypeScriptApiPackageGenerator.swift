import Foundation
import GeneratorBuilder
import GeneratorModels

/// Generates a TypeScript client, built on `fetch`, for an `ApiPackage`.
///
/// The sources are `runtime.ts`, `models.ts`, `operations.ts` and `index.ts`, plus `tanstack-query.ts` for the TanStack
/// Query flavor.
public struct TypeScriptApiPackageGenerator {
    /// The package being generated, without its backend-only operations and the models only they use.
    public let package: ApiPackage
    /// The generator options.
    public let options: TypeScriptGeneratorOptions
    /// ``options`` without the default mappings of names that the contract declares a model with.
    private let emitterOptions: TypeScriptGeneratorOptions

    /// Creates a generator. Backend-only operations are removed from `package`.
    public init(package: ApiPackage, options: TypeScriptGeneratorOptions = .init()) {
        self.package = package.clientAudiencePackage
        self.options = options
        var declared: [ApiTypeSchema] = []
        var seen: Set<UUID> = []
        for dataType in self.package.typeScriptRootDataTypes {
            dataType.appendDeclaredTypeScriptDataTypes(to: &declared, seen: &seen, options: options.with(typeMappings: []))
        }
        let declaredNames = Set(declared.compactMap(\.typeName))
        emitterOptions = options.with(typeMappings: options.typeMappings.filter {
            !(declaredNames.contains($0.apiTypeName) && TypeScriptTypeMapping.defaultMappings.contains($0))
        })
    }

    /// Generates the files and writes them under the package's `targetDirUrl`.
    ///
    /// With ``TypeScriptGeneratedFileOverwritePolicy/replaceManagedFiles``, it then deletes generated files directly in the
    /// source directory that this run didn't produce. Subdirectories are left alone, so they can hold other clients.
    ///
    /// - Throws: Whatever ``generatedFiles()`` throws, ``TypeScriptGeneratedTextFileError`` or a file system error. Files are
    ///   written one at a time, so a failure can leave some of them written.
    public func write() throws {
        let files = try generatedFiles()
        for file in files {
            try file.write(to: package.targetDirUrl, overwritePolicy: options.overwritePolicy)
        }
        if options.overwritePolicy == .replaceManagedFiles {
            // The generated files are all directly in the source directory; a subdirectory may hold another client, such as another major's (`src/generated/v1`).
            try GeneratedFiles.removeStale(
                in: options.sourceDirectory,
                of: package.targetDirUrl,
                generator: .typeScriptClient,
                includingSubdirectories: false,
                keeping: files.map(\.relativePath),
            )
        }
    }

    /// Validates the package and returns the files without writing anything.
    ///
    /// - Returns: The files, with paths relative to the output directory.
    /// - Throws: An error describing why the package or options can't be generated, such as colliding names, an unmapped
    ///   external type, or a package that still has operations that belong to API majors.
    public func generatedFiles() throws -> [TypeScriptGeneratedTextFile] {
        try package.requireResolvedMajors()
        try package.validateContract(mappedTypeNames: Set(options.typeMappings.map(\.apiTypeName)))
        let rootDataTypes = package.typeScriptRootDataTypes
        let dataTypes = allGeneratedDataTypes(from: rootDataTypes)
        try validate(dataTypes: dataTypes, rootDataTypes: rootDataTypes)

        var files = options.layout == .standaloneProject ? projectFiles() : []
        let runtime = TypeScriptRuntimeEmitter().source()
        if options.generateRuntime {
            files.append(sourceFile(name: "runtime.ts", contents: runtime))
        }
        let models = TypeScriptModelEmitter(dataTypes: dataTypes, options: emitterOptions, checkedTypeIDs: checkedTypeIDs(in: dataTypes)).source()
        files.append(sourceFile(name: "models.ts", contents: models))
        let operations = TypeScriptOperationFileEmitter(package: package, options: emitterOptions).source()
        files.append(sourceFile(name: "operations.ts", contents: operations))
        var indexedSources = [(name: "runtime.ts", source: runtime), (name: "models.ts", source: models), (name: "operations.ts", source: operations)]
        if options.flavor == .tanStackQuery {
            let tanStackQuery = TypeScriptTanStackQueryEmitter(package: package, options: emitterOptions).source()
            files.append(sourceFile(name: "tanstack-query.ts", contents: tanStackQuery))
            indexedSources.append((name: "tanstack-query.ts", source: tanStackQuery))
        }
        try validateIndexExports(indexedSources)
        files.append(sourceFile(name: "index.ts", contents: generatedIndex(models: models)))
        if options.layout == .standaloneProject {
            files.append(TypeScriptGeneratedTextFile(relativePath: "src/index.ts", contents: rootIndex()))
        }

        try validateGeneratedFilePaths(files)
        return files
    }

    private func projectFiles() -> [TypeScriptGeneratedTextFile] {
        [
            TypeScriptGeneratedTextFile(relativePath: "package.json", contents: packageJSON()),
            TypeScriptGeneratedTextFile(relativePath: "tsconfig.json", contents: tsconfigJSON())
        ]
    }

    private func sourceFile(name: String, contents: String) -> TypeScriptGeneratedTextFile {
        TypeScriptGeneratedTextFile(relativePath: "\(options.sourceDirectory)/\(name)", contents: contents)
    }

    private func generatedIndex(models: String) -> String {
        let flavorExports = switch options.flavor {
            case .plain:
                ""
            case .tanStackQuery:
                "\nexport * from \"./tanstack-query.js\";"
        }
        // A model can be named like a runtime export (a `Url` model's `decodeUrl`). Two star exports of one name
        // are ambiguous, so the model's export is named explicitly, which takes precedence.
        let sharedNames = models.exportedTypeScriptNames
            .intersection(TypeScriptRuntimeEmitter().source().exportedTypeScriptNames)
        let modelOverrides = sharedNames
            .typeScriptStatements("export", types: models.exportedTypeScriptTypeNames, from: "\"./models.js\"")
            .map { "\n\($0)" }.joined()
        return """
        // Generated code. Do not edit.

        export * from \(options.runtimeModule.tsStringLiteral);
        export * from "./models.js";
        export * from "./operations.js";\(flavorExports)\(modelOverrides)
        """
    }

    /// The index re-exports every source with `export *`, which leaves a name two of them export ambiguous.
    /// Only a model may share a name with a runtime export: the index exports the model's explicitly.
    private func validateIndexExports(_ sources: [(name: String, source: String)]) throws {
        let exports = sources.map { (name: $0.name, names: $0.source.exportedTypeScriptNames) }
        for (index, first) in exports.enumerated() {
            for second in exports[(index + 1)...] where !(first.name == "runtime.ts" && second.name == "models.ts") {
                let shared = first.names.intersection(second.names)
                if !shared.isEmpty {
                    throw TypeScriptGeneratorError.ambiguousExports(names: shared.sorted(), files: [first.name, second.name])
                }
            }
        }
    }

    private func rootIndex() -> String {
        """
        // Generated code. Do not edit.

        export * from \(rootExportPath.tsStringLiteral);
        """
    }

    private var sourcesAreUnderSrc: Bool {
        options.sourceDirectory.hasPrefix("src/")
    }

    private var rootExportPath: String {
        sourcesAreUnderSrc
            ? "./" + options.sourceDirectory.dropFirst(4) + "/index.js"
            : "../" + options.sourceDirectory + "/index.js"
    }

    private func packageJSON() -> String {
        let peerDependencies = switch options.flavor {
            case .plain:
                ""
            case .tanStackQuery:
                #"""
                ,
                  "peerDependencies": {
                    "@tanstack/react-query": "^5.0.0"
                  }
                """#
        }
        let devDependencies = switch options.flavor {
            case .plain:
                #"    "typescript": "^7.1.2""#
            case .tanStackQuery:
                """
                    "@tanstack/react-query": "^5.108.9",
                    "typescript": "^7.1.2"
                """
        }
        return """
        {
          "x-generated": "Generated code. Do not edit.",
          "name": \(options.packageName.tsStringLiteral),
          "version": \(options.packageVersion.tsStringLiteral),
          "type": "module",
          "main": \((sourcesAreUnderSrc ? "./dist/index.js" : "./dist/src/index.js").tsStringLiteral),
          "types": \((sourcesAreUnderSrc ? "./dist/index.d.ts" : "./dist/src/index.d.ts").tsStringLiteral),
          "scripts": {
            "build": "tsc -p tsconfig.json"
          },
          "devDependencies": {
        \(devDependencies)
          }\(peerDependencies)
        }
        """
    }

    private func tsconfigJSON() -> String {
        """
        // Generated code. Do not edit.
        {
          "compilerOptions": {
            "target": "ES2022",
            "lib": ["DOM", "DOM.Iterable", "ES2022"],
            "module": "ES2022",
            "moduleResolution": "Bundler",
            "declaration": true,
            "outDir": "dist",
            "rootDir": \((sourcesAreUnderSrc ? "src" : ".").tsStringLiteral),
            "strict": true,
            "skipLibCheck": true
          },
          "include": ["src/index.ts", \((options.sourceDirectory + "/**/*.ts").tsStringLiteral)]
        }
        """
    }

    private func validate(dataTypes: [ApiTypeSchema], rootDataTypes: [ApiTypeSchema]) throws {
        guard options.layout == .existingProject || options.packageName.isValidTypeScriptPackageName else {
            throw TypeScriptGeneratorError.invalidPackageName(options.packageName)
        }
        guard isValidRelativeDirectory(options.sourceDirectory) else {
            throw TypeScriptGeneratorError.invalidSourceDirectory(options.sourceDirectory)
        }
        if options.generateRuntime, options.runtimeModule != TypeScriptGeneratorOptions.ownRuntimeModule {
            throw TypeScriptGeneratorError.runtimeOutsideSourceDirectory(runtimeModule: options.runtimeModule)
        }

        let typeNames = dataTypes.compactMap { dataType -> String? in
            guard let typeName = dataType.typeName else {
                return nil
            }
            return typeName.tsTypeName
        }
        try validateUnique(typeNames, reason: "has duplicate generated type names")
        for case let .object(typeName, properties, _, _, _, _) in dataTypes {
            try validateUnique(properties.map(\.propertyName.tsPropertyName), reason: "model \(typeName) has duplicate property names")
        }
        try validateGeneratedNames()

        for typeName in unresolvedExternalTypeNames(in: rootDataTypes) {
            if options.mapping(for: typeName) != nil {
                throw TypeScriptGeneratorError.invalidPackage(
                    reason: "the contract declares a model named \(typeName) and also uses the generic type \(typeName); rename the model",
                )
            }
            throw TypeScriptGeneratorError.unresolvedExternalType(typeName)
        }

        for operation in allOperations() {
            if operation.response.dataType != nil,
               let bodyless = operation.clientAcceptableStatuses.first(where: \.isHttpBodylessStatus) {
                throw TypeScriptGeneratorError.typedResponseWithBodylessStatus(operationName: operation.name, statusCode: bodyless)
            }
            for parameter in operation.parameters {
                let emitter = TypeScriptParameterEmitter(dataType: parameter.dataType, options: emitterOptions, declaredTypePrefix: "")
                if let value = emitter.inexactDefault {
                    throw TypeScriptGeneratorError.inexactDefault(operationName: operation.name, parameterName: parameter.rawName, value: value)
                }
            }
        }
    }

    private func validateUnique(_ values: [some Hashable], reason: String) throws {
        guard Set(values).count == values.count else {
            throw TypeScriptGeneratorError.invalidPackage(reason: reason)
        }
    }

    /// Throws an error naming the first two declarations that generate the same name.
    private func validateDistinctNames(of kind: String, _ declarations: [(path: String, generatedName: String)]) throws {
        var paths: [String: String] = [:]
        for (path, generatedName) in declarations {
            if let other = paths.updateValue(path, forKey: generatedName) {
                throw TypeScriptGeneratorError.invalidPackage(reason: "\(kind) \(other) and \(path) generate the same TypeScript names; rename one of them")
            }
        }
    }

    private func validateGeneratedNames() throws {
        try validateUnique(
            package.modules.map(\.tsApiModuleTypeName),
            reason: "has duplicate module type names",
        )
        try validateUnique(
            package.modules.map(\.tsModulePropertyName),
            reason: "has duplicate module property names",
        )

        // Every operation and service of the package is exported from one file, under its module's, service's and own name in a row.
        let services = package.modules.flatMap { module in module.definitions.map { (module: module, service: $0) } }
        try validateDistinctNames(of: "Operations", services.flatMap { module, service in
            service.operations.map { operation in
                (
                    path: "\(module.name).\(service.name).\(operation.name)",
                    generatedName: TypeScriptOperationEmitter(module: module, definition: service, operation: operation, options: emitterOptions).operationPrefix,
                )
            }
        })
        try validateDistinctNames(of: "Services", services.map { module, service in
            (path: "\(module.name).\(service.name)", generatedName: service.tsApiTypeName(moduleName: module.name))
        })

        for module in package.modules {
            try validateUnique(
                module.definitions.map(\.tsApiPropertyName),
                reason: "module \(module.name) has duplicate API property names",
            )
            for definition in module.definitions {
                try validateUnique(
                    definition.operations.map(\.name.tsPropertyName),
                    reason: "definition \(definition.name) has duplicate method names",
                )
                for operation in definition.operations {
                    try validateUnique(
                        operation.expandedParameters.map(\.propertyName.tsPropertyName) + requestReservedNames(operation),
                        reason: "operation \(operation.name) has duplicate request property names",
                    )
                }
            }
        }
    }

    private func requestReservedNames(_ operation: ApiOperation) -> [String] {
        var names: [String] = []
        if operation.path.isRuntime {
            names.append("requestUrl")
        }
        if operation.response.eventStream?.resumable == true {
            names.append("lastEventId")
        }
        switch operation.request {
            case .none:
                break
            case .binary,
                 .file,
                 .multiPart,
                 .json:
                names.append("body")
        }
        if let contentTypePropertyName = operation.request.contentTypePropertyName {
            names.append(contentTypePropertyName)
        }
        return names
    }

    private func isValidRelativeDirectory(_ path: String) -> Bool {
        let components = path.split(separator: "/", omittingEmptySubsequences: false)
        return !path.isEmpty && !path.contains("\\")
            && components.allSatisfy { !$0.isEmpty && $0 != "." && $0 != ".." }
    }

    private func allOperations() -> [ApiOperation] {
        package.modules.flatMap { $0.definitions.flatMap(\.operations) }
    }

    /// The declared types reachable from event data, server message data and dynamic objects, which get strict structural
    /// checks.
    private func checkedTypeIDs(in dataTypes: [ApiTypeSchema]) -> Set<UUID> {
        let eventDataTypes = allOperations().flatMap { operation in
            (operation.response.eventStream?.events.compactMap(\.dataType) ?? [])
                + (operation.response.messageChannel?.serverMessages.compactMap(\.dataType) ?? [])
        }
        let dynamicObjects = dataTypes.filter {
            if case .dynamicObject = $0 {
                true
            } else {
                false
            }
        }
        return Set(allGeneratedDataTypes(from: eventDataTypes + dynamicObjects).compactMap(\.declaredTypeScriptTypeID))
    }

    private func allGeneratedDataTypes(from roots: [ApiTypeSchema]) -> [ApiTypeSchema] {
        var result: [ApiTypeSchema] = []
        var seen: Set<UUID> = []
        for dataType in roots {
            dataType.appendDeclaredTypeScriptDataTypes(to: &result, seen: &seen, options: emitterOptions)
        }
        let declarations = package.declarationsByID
        return result.map { type in type.uuid.flatMap { declarations[$0] } ?? type }
    }

    private func unresolvedExternalTypeNames(in roots: [ApiTypeSchema]) -> [String] {
        var names: Set<String> = []
        var seen: Set<UUID> = []
        for dataType in roots {
            names.formUnion(dataType.externalTypeNames(options: emitterOptions, seen: &seen))
        }
        return names.sorted()
    }

    private func validateGeneratedFilePaths(_ files: [TypeScriptGeneratedTextFile]) throws {
        let paths = try files.map { try $0.validatedPathComponents().joined(separator: "/") }
        guard GeneratedFiles.collidingPaths(paths).isEmpty else {
            throw TypeScriptGeneratorError.invalidSourceDirectory(options.sourceDirectory)
        }
    }
}

private extension ApiPackage {
    var typeScriptRootDataTypes: [ApiTypeSchema] {
        references + modules.flatMap { module in
            module.references + module.definitions.flatMap { definition in
                definition.referencedTypes + definition.operations.flatMap(\.usedTypeScriptDataTypes)
            }
        }
    }
}
