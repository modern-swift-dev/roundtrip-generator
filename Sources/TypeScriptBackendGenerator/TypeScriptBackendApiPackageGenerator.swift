import Foundation
import GeneratorModels

public struct TypeScriptBackendApiPackageGenerator {
    public let package: ApiPackage
    public let options: TypeScriptBackendGeneratorOptions

    /// Serves every API major side by side, each under its own path prefix; see ``ApiPackage/allMajors(pathPrefix:)``.
    public init(package: ApiPackage, options: TypeScriptBackendGeneratorOptions = .init()) {
        self.package = package.allMajors()
        self.options = options
    }

    public func write() throws {
        let files = try generatedFiles()
        let targetDirectory = package.targetDirUrl.resolvingSymlinksInPath().standardizedFileURL
        for file in files {
            try file.write(to: targetDirectory, overwritePolicy: options.overwritePolicy)
        }
        if options.overwritePolicy == .replaceManagedFiles {
            try removeStaleManagedTypeScriptBackendSources(keeping: Set(files.map(\.relativePath)))
        }
    }

    public func generatedFiles() throws -> [TypeScriptBackendGeneratedTextFile] {
        try validate()
        let types = generatedDataTypes()
        let models = TypeScriptBackendModelEmitter(dataTypes: types)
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
            .init(relativePath: "\(sourceRoot)/runtime.ts", contents: TypeScriptBackendRuntimeEmitter(includesMessageChannels: hasMessageChannels).source()),
            .init(relativePath: "\(sourceRoot)/models.ts", contents: models.source()),
            .init(relativePath: "\(sourceRoot)/routes.ts", contents: TypeScriptBackendRoutesEmitter(package: package, models: models).source()),
            .init(relativePath: "\(sourceRoot)/index.ts", contents: generatedIndex())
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
            let successStatuses = operation.successResponses.map(\.status)
            guard Set(successStatuses).count == successStatuses.count,
                  successStatuses.allSatisfy(operation.acceptableStatuses.contains),
                  operation.successResponses.allSatisfy({ success in
                      !success.requiredHeaders.contains(where: \.isEmpty)
                          && Set(success.requiredHeaders.map { $0.lowercased() }).count == success.requiredHeaders.count
                  }) else {
                throw TypeScriptBackendGeneratorError.invalidPackage(reason: "operation \(operation.name) has invalid success response override")
            }
            for error in operation.publicErrors {
                guard (400 ... 599).contains(error.status) else {
                    throw TypeScriptBackendGeneratorError.invalidPackage(reason: "operation \(operation.name) has a non-error public status")
                }
                switch error.response {
                    case .json:
                        break
                    case .none,
                         .binary,
                         .eventStream,
                         .messageChannel:
                        break
                }
            }
            let statuses = operation.acceptableStatuses + operation.publicErrors.map(\.status)
            guard Set(statuses).count == statuses.count else {
                throw TypeScriptBackendGeneratorError.invalidPackage(reason: "operation \(operation.name) has duplicate response statuses")
            }
        }
        try validateGeneratedTypeNames(generatedDataTypes())
        for case let .object(typeName, properties, _, _, _, _) in generatedDataTypes() {
            let names = properties.map(\.propertyName.backendPropertyName)
            guard Set(names).count == names.count else {
                throw TypeScriptBackendGeneratorError.invalidPackage(reason: "model \(typeName) has duplicate property names")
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
        return result
    }

    private func validateGeneratedTypeNames(_ dataTypes: [ApiTypeSchema]) throws {
        var names: [String: (id: UUID, source: String)] = [:]
        for dataType in dataTypes {
            guard let id = dataType.backendDeclaredTypeID,
                  let source = dataType.backendDeclaredTypeName else {
                continue
            }
            let generatedName = source.backendTypeName
            if let existing = names[generatedName], existing.id != id {
                throw TypeScriptBackendGeneratorError.typeNameCollision(
                    generatedName: generatedName,
                    firstType: existing.source,
                    secondType: source,
                )
            }
            names[generatedName] = (id, source)
        }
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

    private func packageJSON() -> String {
        let webSocketDependency = hasMessageChannels ? ",\n    \"ws\": \"^8.23.0\"" : ""
        let webSocketTypes = hasMessageChannels ? "\n    \"@types/ws\": \"^8.18.1\"," : ""
        return """
        {
          "x-generated": "Generated code. Do not edit.",
          "name": \(options.packageName.backendStringLiteral),
          "version": \(options.packageVersion.backendStringLiteral),
          "type": "module",
          "main": "./dist/index.js",
          "types": "./dist/index.d.ts",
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
            "rootDir": "src",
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

        export * from "./generated/index.js";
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
        } from "./generated/routes.js";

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

    private func generatedIndex() -> String {
        """
        // Generated code. Do not edit.

        export * from "./runtime.js";
        export * from "./models.js";
        export * from "./routes.js";
        """
    }

    private func isValidRelativeDirectory(_ path: String) -> Bool {
        let components = path.split(separator: "/", omittingEmptySubsequences: false)
        return !path.isEmpty
            && !path.contains("\\")
            && components.allSatisfy { !$0.isEmpty && $0 != "." && $0 != ".." }
    }

    private func validateGeneratedFilePaths(_ files: [TypeScriptBackendGeneratedTextFile]) throws {
        var paths: Set<String> = []
        for file in files {
            let path = try file.validatedPathComponents().joined(separator: "/")
            guard paths.insert(path).inserted else {
                throw TypeScriptBackendGeneratorError.invalidSourceDirectory(options.sourceDirectory)
            }
        }
        for path in paths {
            var components = path.split(separator: "/")
            while components.count > 1 {
                components.removeLast()
                guard !paths.contains(components.joined(separator: "/")) else {
                    throw TypeScriptBackendGeneratorError.invalidSourceDirectory(options.sourceDirectory)
                }
            }
        }
    }

    /// Removes generated files this backend no longer writes. Its files are all directly in the source directory, so
    /// subdirectories are left alone: one may hold a generated client.
    private func removeStaleManagedTypeScriptBackendSources(keeping relativePaths: Set<String>) throws {
        let sourceURL = options.sourceDirectory
            .split(separator: "/")
            .map(String.init)
            .reduce(package.targetDirUrl) { $0.appendingPathComponent($1, isDirectory: true) }
        guard FileManager.default.fileExists(atPath: sourceURL.path) else {
            return
        }

        let enumerator = FileManager.default.enumerator(
            at: sourceURL,
            includingPropertiesForKeys: [.isRegularFileKey],
            options: [.skipsHiddenFiles, .skipsSubdirectoryDescendants],
        )
        let basePath = package.targetDirUrl.resolvingSymlinksInPath().standardizedFileURL.path
        while let fileURL = enumerator?.nextObject() as? URL {
            let values = try fileURL.resourceValues(forKeys: [.isRegularFileKey])
            guard values.isRegularFile == true else {
                continue
            }
            let filePath = fileURL.resolvingSymlinksInPath().standardizedFileURL.path
            guard filePath.hasPrefix(basePath + "/") else {
                continue
            }
            let relativePath = String(filePath.dropFirst(basePath.count + 1))
            guard !relativePaths.contains(relativePath) else {
                continue
            }
            let contents = (try? String(contentsOf: fileURL, encoding: .utf8)) ?? ""
            guard contents.hasPrefix(TypeScriptBackendGeneratedTextFile.managedHeader) else {
                continue
            }
            try FileManager.default.removeItem(at: fileURL)
        }
    }
}
