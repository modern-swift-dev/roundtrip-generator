import Foundation
import GeneratorBuilder
import GeneratorModels

/// Generates TypeScript server code, built on Express and Zod, for an `ApiPackage`.
///
/// The sources are `runtime.ts`, `models.ts`, `routes.ts` and `index.ts`. Backend-only operations are included. Operations
/// with absolute or runtime paths get no route.
public struct TypeScriptBackendApiPackageGenerator {
    /// The package being generated, with each API major's operations in their own module copies.
    public let package: ApiPackage
    /// The generator options.
    public let options: TypeScriptBackendGeneratorOptions

    /// Serves every API major side by side, each under its own path prefix; see `ApiPackage.allMajors(pathPrefix:)`.
    public init(package: ApiPackage, options: TypeScriptBackendGeneratorOptions = .init()) {
        self.package = package.allMajors()
        self.options = options
    }

    /// Generates the files and writes them under the package's `targetDirUrl`.
    ///
    /// With ``TypeScriptBackendGeneratedFileOverwritePolicy/replaceManagedFiles``, it then deletes generated files directly in
    /// the source directory that this run didn't produce. Subdirectories are left alone, so they can hold a generated client.
    /// In an existing project, it also keeps the `src/app.ts` that a standalone project generated.
    ///
    /// - Throws: Whatever ``generatedFiles()`` throws, ``TypeScriptBackendGeneratedTextFileError`` or a file system error.
    ///   Files are written one at a time, so a failure can leave some of them written.
    public func write() throws {
        let files = try generatedFiles()
        for file in files {
            try file.write(to: package.targetDirUrl, overwritePolicy: options.overwritePolicy)
        }
        if options.overwritePolicy == .replaceManagedFiles {
            // The generated files are all directly in the source directory; a subdirectory may hold a generated client.
            try GeneratedFiles.removeStale(
                in: options.sourceDirectory,
                of: package.targetDirUrl,
                generator: .express,
                includingSubdirectories: false,
                keeping: files.map(\.relativePath),
                // An application that moved from the standalone layout may still start through its generated entry point.
                where: { path, _ in options.layout == .standaloneProject || path != "src/app.ts" },
            )
        }
    }

    /// Validates the package and returns the files without writing anything.
    ///
    /// - Returns: The files, with paths relative to the output directory.
    /// - Throws: ``TypeScriptBackendGeneratorError``, or `ApiValidationError` if the package breaks a rule shared by all
    ///   targets.
    public func generatedFiles() throws -> [TypeScriptBackendGeneratedTextFile] {
        try validate()
        let types = generatedDataTypes()
        let typeNames = try generatedTypeNames(types)
        let runtime = TypeScriptBackendRuntimeEmitter(includesMessageChannels: hasMessageChannels).source()
        let models = TypeScriptBackendModelEmitter(dataTypes: types, typeNames: typeNames, recursiveTypeIDs: package.recursiveTypeIDs).source()
        let routes = TypeScriptBackendRoutesEmitter(package: package, models: .init(dataTypes: types, typeNames: typeNames, destination: .routes)).source()
        if typeNames.values.contains("PagedResults"), (models + routes).contains("PagedResults<") {
            throw TypeScriptBackendGeneratorError.invalidPackage(
                reason: "the contract declares a model named PagedResults and also has paged results; rename the model",
            )
        }
        let sourceRoot = options.sourceDirectory
        var files: [TypeScriptBackendGeneratedTextFile] = []
        if options.layout == .standaloneProject {
            files += [
                .init(relativePath: "package.json", contents: packageJSON()),
                .init(relativePath: "tsconfig.json", contents: tsconfigJSON()),
                .init(relativePath: "src/index.ts", contents: rootIndex()),
                .init(relativePath: "src/app.ts", contents: appBootstrap())
            ]
        }
        files += [
            .init(relativePath: "\(sourceRoot)/runtime.ts", contents: runtime),
            .init(relativePath: "\(sourceRoot)/models.ts", contents: models),
            .init(relativePath: "\(sourceRoot)/routes.ts", contents: routes),
            .init(relativePath: "\(sourceRoot)/index.ts", contents: generatedIndex(models: models, others: [runtime, routes]))
        ]
        try validateGeneratedFilePaths(files)
        return files
    }

    private func validate() throws {
        try package.validateContract()
        guard options.layout == .existingProject || options.packageName.isValidBackendPackageName else {
            throw TypeScriptBackendGeneratorError.invalidPackageName(options.packageName)
        }
        guard isValidRelativeDirectory(options.sourceDirectory) else {
            throw TypeScriptBackendGeneratorError.invalidSourceDirectory(options.sourceDirectory)
        }
        for operation in allOperations() {
            try validate(operation: operation)
            // Schema bindings apply to an operation's input and output, not to channel messages.
            if operation.response.messageChannel?.dataTypes.contains(where: \.containsBackendCustomizableType) == true {
                throw TypeScriptBackendGeneratorError.invalidPackage(
                    reason: "operation \(operation.name) has a channel message whose data needs a schema binding, which message channels do not support",
                )
            }
            // They have no schema binding either, so nothing would validate such data.
            for error in operation.publicErrors {
                if let typeName = error.response.dataType?.backendExternalTypeName {
                    throw TypeScriptBackendGeneratorError.invalidPackage(
                        reason: "operation \(operation.name) has public error \(error.status) with the external type \(typeName), which the server cannot validate",
                    )
                }
            }
        }
        try validateHandlerNames()
        for case let .object(typeName, properties, _, _, _, _) in generatedDataTypes() {
            let names = properties.map(\.propertyName.backendPropertyName)
            guard Set(names).count == names.count else {
                throw TypeScriptBackendGeneratorError.invalidPackage(reason: "model \(typeName) has duplicate property names")
            }
        }
    }

    /// Refuses two operations whose module, service and operation names join to the same name, which names their handlers and types.
    private func validateHandlerNames() throws {
        var paths: [String: String] = [:]
        for module in package.modules {
            for definition in module.definitions {
                for operation in definition.operations {
                    guard case .relative = operation.path else {
                        continue
                    }
                    let path = "\(module.name).\(definition.name).\(operation.name)"
                    let name = "\(module.name.backendTypeName)\(definition.name.backendTypeName)\(operation.name.backendTypeName)".backendPropertyName
                    if let other = paths.updateValue(path, forKey: name) {
                        throw TypeScriptBackendGeneratorError.invalidPackage(
                            reason: "operations \(other) and \(path) have the same handler name \(name); rename one of them",
                        )
                    }
                }
            }
        }
    }

    private func validate(operation: ApiOperation) throws {
        let parameters = operation.backendParameters
        let propertyNames = parameters.map(\.propertyName.backendPropertyName)
        guard Set(propertyNames).count == propertyNames.count else {
            throw TypeScriptBackendGeneratorError.invalidPackage(reason: "operation \(operation.name) has duplicate parameter property names")
        }
        if hasBackendBody(operation), propertyNames.contains("body") {
            throw TypeScriptBackendGeneratorError.invalidPackage(reason: "operation \(operation.name) has a parameter that collides with the body input")
        }
    }

    private func hasBackendBody(_ operation: ApiOperation) -> Bool {
        switch operation.request {
            case .none: false
            case .json,
                 .binary,
                 .file,
                 .multiPart: true
        }
    }

    private func generatedDataTypes() -> [ApiTypeSchema] {
        var result: [ApiTypeSchema] = []
        var seen: Set<UUID> = []
        for dataType in packageDataTypes() {
            dataType.appendBackendDeclaredTypes(to: &result, seen: &seen)
        }
        let declarations = package.declarationsByID
        return result.map { type in type.backendDeclaredTypeID.flatMap { declarations[$0] } ?? type }
    }

    /// The generated name of each type. All models are in one file, so types whose names clash get the name of their module
    /// in front, and that of their service if they still clash.
    private func generatedTypeNames(_ dataTypes: [ApiTypeSchema]) throws -> [UUID: String] {
        let scopes = typeScopes()
        let types = dataTypes.compactMap { type -> (id: UUID, source: String, names: [String])? in
            guard let id = type.backendDeclaredTypeID, let source = type.backendDeclaredTypeName else {
                return nil
            }
            let scope = scopes[id] ?? []
            return (id, source, (0 ... scope.count).map { "\(scope.prefix($0).joined())\(source.backendTypeName)" })
        }
        var scopeLengths: [UUID: Int] = [:]
        while true {
            let clashes = Dictionary(grouping: types) { $0.names[scopeLengths[$0.id, default: 0]] }.filter { $0.value.count > 1 }
            guard !clashes.isEmpty else {
                return Dictionary(uniqueKeysWithValues: types.map { ($0.id, $0.names[scopeLengths[$0.id, default: 0]]) })
            }
            for clash in clashes.sorted(by: { $0.key < $1.key }).map(\.value) {
                let extendable = clash.filter { scopeLengths[$0.id, default: 0] < $0.names.count - 1 }
                guard !extendable.isEmpty else {
                    throw TypeScriptBackendGeneratorError.typeNameCollision(
                        generatedName: clash[1].source.backendTypeName,
                        firstType: clash[0].source,
                        secondType: clash[1].source,
                    )
                }
                for type in extendable {
                    scopeLengths[type.id, default: 0] += 1
                }
            }
        }
    }

    /// The names of the module and the service that declare each type. A type written out in another one has its scope.
    private func typeScopes() -> [UUID: [String]] {
        var scopes: [UUID: [String]] = [:]
        func add(_ types: [ApiTypeSchema], _ scope: [String]) {
            for id in types.flatMap(\.withInlineTypes).compactMap(\.uuid) where scopes[id] == nil {
                scopes[id] = scope
            }
        }
        add(package.references + package.commonReferences, [])
        let modules = package.modules + package.referencedModules
        for module in modules {
            add(module.references, [module.name.backendTypeName])
            for definition in module.definitions {
                add(definition.referencedTypes, [module.name.backendTypeName, definition.name.backendTypeName])
            }
        }
        for module in modules {
            for definition in module.definitions {
                add(definition.operations.flatMap(\.backendDataTypes), [module.name.backendTypeName, definition.name.backendTypeName])
            }
        }
        return scopes
    }

    private func packageDataTypes() -> [ApiTypeSchema] {
        package.references
            + package.modules.flatMap { module in
                module.references
                    + module.definitions.flatMap { definition in
                        definition.referencedTypes + definition.operations.flatMap(\.backendDataTypes)
                    }
            }
    }

    private func allOperations() -> [ApiOperation] {
        package.modules.flatMap { $0.definitions.flatMap(\.operations) }.filter {
            if case .relative = $0.path {
                return true
            }
            return false
        }
    }

    private var hasMessageChannels: Bool {
        allOperations().contains { $0.response.messageChannel != nil }
    }

    private var sourcesAreUnderSrc: Bool {
        options.sourceDirectory.hasPrefix("src/")
    }

    /// The path of a generated module, as `src/index.ts` and `src/app.ts` import it.
    private func importPath(of module: String) -> String {
        sourcesAreUnderSrc
            ? "./\(options.sourceDirectory.dropFirst(4))/\(module).js"
            : "../\(options.sourceDirectory)/\(module).js"
    }

    private func packageJSON() -> String {
        let webSocketDependency = hasMessageChannels ? ",\n    \"ws\": \"^8.23.0\"" : ""
        let webSocketTypes = hasMessageChannels ? "\n    \"@types/ws\": \"^8.18.1\"," : ""
        return """
        {
          "x-generated": "Generated code. Do not edit.",
          "name": \(options.packageName.backendStringLiteral),
          "version": \(options.packageVersion.backendStringLiteral),
          "type": "module",
          "main": \((sourcesAreUnderSrc ? "./dist/index.js" : "./dist/src/index.js").backendStringLiteral),
          "types": \((sourcesAreUnderSrc ? "./dist/index.d.ts" : "./dist/src/index.d.ts").backendStringLiteral),
          "scripts": {
            "build": "tsc -p tsconfig.json"
          },
          "dependencies": {
            "express": "^5.3.0",
            "lossless-json": "^4.3.4",
            "zod": "^4.6.7"\(webSocketDependency)
          },
          "devDependencies": {
            "@types/express": "^5.0.6",
            "@types/node": "^26.6.12",\(webSocketTypes)
            "typescript": "^7.1.2"
          }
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
            "module": "NodeNext",
            "moduleResolution": "NodeNext",
            "declaration": true,
            "outDir": "dist",
            "rootDir": \((sourcesAreUnderSrc ? "src" : ".").backendStringLiteral),
            "strict": true,
            "esModuleInterop": true,
            "skipLibCheck": true
          },
          "include": ["src/**/*.ts"]
        }
        """
    }

    private func rootIndex() -> String {
        """
        // Generated code. Do not edit.

        export * from \(importPath(of: "index").backendStringLiteral);
        export * from "./app.js";
        """
    }

    private func appBootstrap() -> String {
        """
        // Generated code. Do not edit.

        import express, { type Express } from "express";
        import {
            registerGeneratedRoutes,
            type GeneratedHandlers,
            type GeneratedMultipartAdapters,
            type GeneratedRequestIntegration,
            type GeneratedSchemaBindings,
            type GeneratedRouteOptions
        } from \(importPath(of: "routes").backendStringLiteral);

        export function createApp<Bindings extends GeneratedSchemaBindings = {}, Integration extends GeneratedRequestIntegration = {}, Multipart extends GeneratedMultipartAdapters = {}>(
            handlers: GeneratedHandlers<Bindings, Integration, Multipart>,
            bindings?: Bindings,
            options?: GeneratedRouteOptions<Integration, Multipart>,
        ): Express {
            const app = express();
            registerGeneratedRoutes(app, handlers, bindings, options);
            return app;
        }
        """
    }

    private func generatedIndex(models: String, others: [String]) -> String {
        // Two star exports of one name are ambiguous. A name of a model that another file also exports is exported by name,
        // which takes precedence, so it is the model's.
        let sharedNames = models.exportedTypeScriptNames.intersection(others.flatMap(\.exportedTypeScriptNames))
        let modelOverrides = sharedNames
            .typeScriptStatements("export", types: models.exportedTypeScriptTypeNames, from: "\"./models.js\"")
            .map { "\n\($0)" }.joined()
        return """
        // Generated code. Do not edit.

        export * from "./runtime.js";
        export * from "./models.js";
        export * from "./routes.js";\(modelOverrides)
        """
    }

    private func isValidRelativeDirectory(_ path: String) -> Bool {
        let components = path.split(separator: "/", omittingEmptySubsequences: false)
        return !path.isEmpty
            && !path.contains("\\")
            && components.allSatisfy { !$0.isEmpty && $0 != "." && $0 != ".." }
    }

    private func validateGeneratedFilePaths(_ files: [TypeScriptBackendGeneratedTextFile]) throws {
        let paths = try files.map { try $0.validatedPathComponents().joined(separator: "/") }
        guard GeneratedFiles.collidingPaths(paths).isEmpty else {
            throw TypeScriptBackendGeneratorError.invalidSourceDirectory(options.sourceDirectory)
        }
    }
}
