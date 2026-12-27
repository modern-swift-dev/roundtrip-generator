import Foundation

/// Controls whether generation owns project scaffolding or only generated sources.
public enum TypeScriptBackendProjectLayout: Sendable, Equatable {
    /// Writes `package.json`, `tsconfig.json`, `src/index.ts`, an Express `src/app.ts` and the sources in the source directory.
    case standaloneProject
    /// Writes only the sources in the source directory. The host supplies the application, TypeScript configuration and npm
    /// dependencies.
    case existingProject
}

/// What the generator does with files that already exist in the output directory.
public enum TypeScriptBackendGeneratedFileOverwritePolicy: Sendable, Equatable {
    /// Throws if a destination file exists, even a generated one, and deletes nothing. Files written before the failure stay.
    case neverOverwriteExisting
    /// Replaces files that carry the generated-code marker and throws for any other existing file.
    ///
    /// ``TypeScriptBackendApiPackageGenerator/write()`` also deletes marked files directly in the source directory that it no
    /// longer generates.
    case replaceManagedFiles
}

/// Options for the Express server code that ``TypeScriptBackendApiPackageGenerator`` writes.
public struct TypeScriptBackendGeneratorOptions: Sendable, Equatable {
    /// Whether the output includes the npm project and application files or only the generated sources.
    public let layout: TypeScriptBackendProjectLayout
    /// The `name` in `package.json`. Only standalone projects use and validate it.
    public let packageName: String
    /// The `version` in `package.json`.
    public let packageVersion: String
    /// The directory of the generated `runtime.ts`, `models.ts`, `routes.ts` and `index.ts`, relative to the output directory.
    ///
    /// It can't be empty or contain a backslash or a `.`, `..` or empty component. In a standalone project, it can't clash with
    /// the project's own files either, so it can't be `src`.
    public let sourceDirectory: String
    /// What to do when a file the generator is about to write already exists.
    public let overwritePolicy: TypeScriptBackendGeneratedFileOverwritePolicy

    /// Creates options with every setting explicit.
    ///
    /// - Parameters:
    ///   - packageName: The `name` in `package.json`.
    ///   - packageVersion: The `version` in `package.json`.
    ///   - sourceDirectory: The directory of the generated sources.
    ///   - overwritePolicy: What to do with files that already exist.
    ///   - layout: Whether to write project files or only sources.
    public init(
        packageName: String = "generated-backend",
        packageVersion: String = "1.0.0",
        sourceDirectory: String = "src/generated",
        overwritePolicy: TypeScriptBackendGeneratedFileOverwritePolicy = .replaceManagedFiles,
        layout: TypeScriptBackendProjectLayout = .standaloneProject,
    ) {
        self.layout = layout
        self.packageName = packageName
        self.packageVersion = packageVersion
        self.sourceDirectory = sourceDirectory
        self.overwritePolicy = overwritePolicy
    }

    /// Options for an npm package with its own project files and Express application.
    ///
    /// - Parameters:
    ///   - packageName: The `name` in `package.json`.
    ///   - sourceDirectory: The directory of the generated sources.
    public static func standaloneProject(
        packageName: String = "generated-backend",
        sourceDirectory: String = "src/generated",
    ) -> Self {
        Self(packageName: packageName, sourceDirectory: sourceDirectory)
    }

    /// Options that write only the sources, into an existing project.
    ///
    /// - Parameter sourceDirectory: The directory of the generated sources.
    public static func existingProject(sourceDirectory: String = "src/generated") -> Self {
        Self(sourceDirectory: sourceDirectory, layout: .existingProject)
    }
}
