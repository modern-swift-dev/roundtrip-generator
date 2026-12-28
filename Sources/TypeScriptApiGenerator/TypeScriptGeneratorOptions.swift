import Foundation
import GeneratorBuilder
import GeneratorModels

/// Options for the TypeScript client that ``TypeScriptApiPackageGenerator`` writes.
public struct TypeScriptGeneratorOptions: Sendable, Equatable {
    /// Whether the output includes the npm project files or only TypeScript sources.
    public let layout: TypeScriptProjectLayout
    /// The `name` in `package.json`. Only standalone projects use and validate it.
    public let packageName: String
    /// The `version` in `package.json`.
    public let packageVersion: String
    /// The directory of the generated `.ts` files, relative to the output directory.
    ///
    /// It can't be empty or contain a backslash or a `.`, `..` or empty component.
    public let sourceDirectory: String
    /// The TypeScript types that stand in for API types of the same name, wherever the contract uses them.
    ///
    /// No model is generated for a mapped type, also when the contract declares it, and its values are passed on as they are
    /// in the JSON. `models.ts` and `operations.ts` each get the import statements of the mapped types they use. A model that
    /// the contract declares with the name of a default mapping takes its place.
    public let typeMappings: [TypeScriptTypeMapping]
    /// Whether to write `runtime.ts`, the client runtime, into ``sourceDirectory``.
    public let generateRuntime: Bool
    /// The module the generated code imports the runtime from, relative to `sourceDirectory`: its own `./runtime.js`
    /// unless another client's runtime is shared.
    public let runtimeModule: String
    /// Which helpers are generated on top of the plain client.
    public let flavor: TypeScriptGeneratorFlavor
    /// What to do when a file the generator is about to write already exists.
    public let overwritePolicy: TypeScriptGeneratedFileOverwritePolicy

    /// Options for an npm package with its own `package.json`, `tsconfig.json` and runtime.
    ///
    /// - Parameters:
    ///   - packageName: The `name` in `package.json`.
    ///   - sourceDirectory: The directory of the generated sources.
    ///   - flavor: Which helpers to generate on top of the plain client.
    public static func standaloneProject(packageName: String = "generated-api", sourceDirectory: String = "src/generated", flavor: TypeScriptGeneratorFlavor = .plain) -> Self {
        Self(packageName: packageName, sourceDirectory: sourceDirectory, flavor: flavor)
    }

    /// Generates sources only. The host supplies TypeScript configuration and any flavor dependencies.
    ///
    /// Pass `runtimeModule` to use the runtime of another client generated into the same project, such as the client
    /// of another API major (`"../generated/runtime.js"`): this client then generates no runtime of its own.
    public static func existingProject(sourceDirectory: String = "src/generated", flavor: TypeScriptGeneratorFlavor = .plain, runtimeModule: String? = nil) -> Self {
        Self(
            sourceDirectory: sourceDirectory,
            generateRuntime: runtimeModule == nil,
            runtimeModule: runtimeModule,
            flavor: flavor,
            layout: .existingProject,
        )
    }

    /// Creates options with every setting explicit. The defaults produce a standalone plain client with its runtime.
    ///
    /// - Parameters:
    ///   - packageName: The `name` in `package.json`.
    ///   - packageVersion: The `version` in `package.json`.
    ///   - sourceDirectory: The directory of the generated sources.
    ///   - typeMappings: The complete list of type mappings. Passing a list replaces the default mappings; use
    ///     ``mapping(_:)`` to add to them instead.
    ///   - generateRuntime: Whether to write the client runtime.
    ///   - runtimeModule: The module the generated code imports the runtime from. `nil` means the client's own
    ///     `./runtime.js`. Set another module only when `generateRuntime` is `false`, or generation throws.
    ///   - flavor: Which helpers to generate on top of the plain client.
    ///   - overwritePolicy: What to do with files that already exist.
    ///   - layout: Whether to write project files or only sources.
    public init(
        packageName: String = "generated-api",
        packageVersion: String = "1.0.0",
        sourceDirectory: String = "src/generated",
        typeMappings: [TypeScriptTypeMapping] = TypeScriptTypeMapping.defaultMappings,
        generateRuntime: Bool = true,
        runtimeModule: String? = nil,
        flavor: TypeScriptGeneratorFlavor = .plain,
        overwritePolicy: TypeScriptGeneratedFileOverwritePolicy = .replaceManagedFiles,
        layout: TypeScriptProjectLayout = .standaloneProject,
    ) {
        self.layout = layout
        self.packageName = packageName
        self.packageVersion = packageVersion
        self.sourceDirectory = sourceDirectory
        self.typeMappings = typeMappings
        self.generateRuntime = generateRuntime
        self.runtimeModule = runtimeModule ?? Self.ownRuntimeModule
        self.flavor = flavor
        self.overwritePolicy = overwritePolicy
    }

    /// Adds a mapping while preserving existing mappings, replacing any mapping for the same API type.
    public func mapping(_ mapping: TypeScriptTypeMapping) -> Self {
        with(typeMappings: typeMappings.filter { $0.apiTypeName != mapping.apiTypeName } + [mapping])
    }

    func with(typeMappings: [TypeScriptTypeMapping]) -> Self {
        Self(
            packageName: packageName,
            packageVersion: packageVersion,
            sourceDirectory: sourceDirectory,
            typeMappings: typeMappings,
            generateRuntime: generateRuntime,
            runtimeModule: runtimeModule,
            flavor: flavor,
            overwritePolicy: overwritePolicy,
            layout: layout,
        )
    }

    static let ownRuntimeModule = "./runtime.js"

    /// Returns the type mapping for an API type name, or `nil` if the type isn't mapped.
    public func mapping(for apiTypeName: String) -> TypeScriptTypeMapping? {
        typeMappings.first { $0.apiTypeName == apiTypeName }
    }

    /// The import statements of the mappings that a source with these identifiers uses.
    func mappedImports(usedBy identifiers: Set<String>) -> [String] {
        typeMappings.flatMap(\.imports).withoutDuplicates().filter { statement in
            let imported = statement.referencedTypeScriptIdentifiers.subtracting(["import", "type", "from", "as"])
            return imported.isEmpty || !imported.isDisjoint(with: identifiers)
        }
    }

    /// Returns the mapping of a declared or external type, or `nil` for any other type and when the type isn't mapped.
    func mapping(for dataType: ApiTypeSchema) -> TypeScriptTypeMapping? {
        dataType.declaredTypeScriptTypeID == nil ? nil : dataType.typeName.flatMap(mapping(for:))
    }
}

/// The helpers the TypeScript client is generated with.
public enum TypeScriptGeneratorFlavor: Sendable, Equatable {
    /// The runtime, models, request builders and service classes, without dependencies.
    case plain
    /// Adds `tanstack-query.ts`, query and mutation helpers for TanStack Query (`@tanstack/react-query`). Event streams and
    /// message channels get no helper.
    ///
    /// A standalone `package.json` declares the dependency.
    case tanStackQuery
}

/// Replaces an API type with an existing TypeScript type in the generated client.
public struct TypeScriptTypeMapping: Sendable, Equatable {
    /// The name of the API type to replace.
    public let apiTypeName: String
    /// The TypeScript type written in place of it.
    public let typeScriptType: String
    /// Complete `import` statements, such as `import type { Money } from "money";`, written verbatim.
    public let imports: [String]

    /// Creates a mapping.
    public init(apiTypeName: String, typeScriptType: String, imports: [String] = []) {
        self.apiTypeName = apiTypeName
        self.typeScriptType = typeScriptType
        self.imports = imports
    }

    /// Mappings of `DateInterval`, `LocalizedData`, `PagedResults` and `PatchableValue` to the runtime types of the same
    /// names.
    public static let defaultMappings: [TypeScriptTypeMapping] = [
        .init(apiTypeName: "DateInterval", typeScriptType: "DateInterval"),
        .init(apiTypeName: "LocalizedData", typeScriptType: "LocalizedData"),
        .init(apiTypeName: "PagedResults", typeScriptType: "PagedResults"),
        .init(apiTypeName: "PatchableValue", typeScriptType: "PatchableValue")
    ]
}

/// What the generator does with files that already exist in the output directory.
public enum TypeScriptGeneratedFileOverwritePolicy: Sendable, Equatable {
    /// Replaces files that carry the generated-code marker and throws for any other existing file.
    ///
    /// ``TypeScriptApiPackageGenerator/write()`` also deletes marked files directly in the source directory that it no longer
    /// generates.
    case replaceManagedFiles
    /// Throws if a destination file exists, even a generated one, and deletes nothing. Files written before the failure stay.
    case neverOverwriteExisting
}

/// Controls whether generation owns project scaffolding or only generated sources.
public enum TypeScriptProjectLayout: Sendable, Equatable {
    /// Writes `package.json`, `tsconfig.json`, the sources in the source directory and a `src/index.ts` that re-exports them.
    case standaloneProject
    /// Writes only the sources in the source directory.
    case existingProject
}
