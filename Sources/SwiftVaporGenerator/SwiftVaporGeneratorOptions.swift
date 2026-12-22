import Foundation

/// The layout, names and dependencies of a generated Vapor server.
public struct SwiftVaporGeneratorOptions: Sendable, Equatable {
    /// Whether to generate a whole project or only sources for your own.
    public let layout: SwiftVaporProjectLayout
    /// The package name in the generated `Package.swift`.
    public let appName: String
    /// The name of the server library target. Sources go in `Sources/<moduleName>`.
    public let moduleName: String
    /// The tools version of the generated `Package.swift`, and the tag of the `swift` image in the Dockerfile.
    public let swiftToolsVersion: String
    /// The lowest Vapor version the generated `Package.swift` accepts, up to the next major.
    public let vaporVersion: String
    /// Extra entries of the manifest's `dependencies`, each written as Swift source such as
    /// `.package(url: "…", from: "1.0.0")`.
    public let additionalPackageDependencies: [String]
    /// Extra entries of the library target's `dependencies`, each written as Swift source such as
    /// `.product(name: "Fluent", package: "fluent")`.
    public let additionalTargetDependencies: [String]
    /// What to do when a file to write already exists.
    public let overwritePolicy: SwiftVaporGeneratedFileOverwritePolicy
    /// Whether a standalone project includes `Package.swift`.
    public let generatePackage: Bool
    /// Whether a standalone project includes the `Run` executable.
    public let generateRunTarget: Bool
    /// Whether a standalone project includes a Dockerfile. It needs ``generatePackage`` and
    /// ``generateRunTarget`` too.
    public let generateDockerfile: Bool

    /// Options for a complete project: sources, manifest, `Run` executable and Dockerfile.
    public static func standaloneProject(appName: String = "GeneratedApi", moduleName: String = "App") -> Self {
        Self(appName: appName, moduleName: moduleName)
    }

    /// Generates route and model sources. The host configures Vapor and registers the generated routes.
    public static func existingProject(moduleName: String = "App") -> Self {
        Self(moduleName: moduleName, generatePackage: false, generateRunTarget: false, generateDockerfile: false, layout: .existingProject)
    }

    /// Creates options. Each parameter sets the property of the same name.
    ///
    /// The `generate…` flags are ignored for ``SwiftVaporProjectLayout/existingProject``.
    public init(
        appName: String = "GeneratedApi",
        moduleName: String = "App",
        swiftToolsVersion: String = "6.0",
        vaporVersion: String = "4.122.4",
        additionalPackageDependencies: [String] = [],
        additionalTargetDependencies: [String] = [],
        overwritePolicy: SwiftVaporGeneratedFileOverwritePolicy = .replaceManagedFiles,
        generatePackage: Bool = true,
        generateRunTarget: Bool = true,
        generateDockerfile: Bool = true,
        layout: SwiftVaporProjectLayout = .standaloneProject,
    ) {
        self.layout = layout
        self.appName = appName
        self.moduleName = moduleName
        self.swiftToolsVersion = swiftToolsVersion
        self.vaporVersion = vaporVersion
        self.additionalPackageDependencies = additionalPackageDependencies
        self.additionalTargetDependencies = additionalTargetDependencies
        self.overwritePolicy = overwritePolicy
        self.generatePackage = generatePackage
        self.generateRunTarget = generateRunTarget
        self.generateDockerfile = generateDockerfile
    }
}

/// Which existing files generation may replace.
public enum SwiftVaporGeneratedFileOverwritePolicy: Sendable, Equatable {
    /// Replace files marked as generated, remove stale generated sources, and fail on any other existing file.
    case replaceManagedFiles
    /// Fail on any existing file.
    case neverOverwriteExisting
}

/// Controls whether generation owns project scaffolding or only generated sources.
public enum SwiftVaporProjectLayout: Sendable, Equatable {
    /// A project with `configure`, and optionally a manifest, `Run` executable and Dockerfile.
    case standaloneProject
    /// Only the module's sources, to add to a project you maintain.
    case existingProject
}
