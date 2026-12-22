import Foundation
import KotlinSupport

/// A repository entry in a `repositories` block.
public enum KotlinGradleRepository: Sendable, Equatable {
    /// `gradlePluginPortal()`
    case gradlePluginPortal
    /// `mavenCentral()`
    case mavenCentral
    /// `google()`
    case google
    /// A Maven repository at a URL: `maven(url = uri("…"))`. The URL is escaped.
    case maven(url: String)
    /// A Kotlin DSL statement written verbatim.
    case custom(String)

    func render() -> String {
        switch self {
            case .gradlePluginPortal:
                "gradlePluginPortal()"
            case .mavenCentral:
                "mavenCentral()"
            case .google:
                "google()"
            case let .maven(url):
                "maven(url = uri(\(kotlinGradleStringLiteral(url))))"
            case let .custom(statement):
                statement
        }
    }
}

/// Gradle's `RepositoriesMode`, which decides between repositories declared in the settings script and in build scripts.
public enum KotlinGradleRepositoriesMode: Sendable, Equatable {
    /// `FAIL_ON_PROJECT_REPOS`: the build fails if a project declares repositories.
    case failOnProjectRepos
    /// `PREFER_SETTINGS`: repositories declared by projects are ignored.
    case preferSettings
    /// `PREFER_PROJECT`: repositories declared by a project replace those in the settings.
    case preferProject

    var expression: String {
        switch self {
            case .failOnProjectRepos:
                "RepositoriesMode.FAIL_ON_PROJECT_REPOS"
            case .preferSettings:
                "RepositoriesMode.PREFER_SETTINGS"
            case .preferProject:
                "RepositoriesMode.PREFER_PROJECT"
        }
    }
}

/// A plugin line in a `plugins` block.
public enum KotlinGradlePlugin: Sendable, Equatable {
    /// A Kotlin plugin, written as `kotlin("module")`. A `nil` `version` or `apply` leaves that clause out.
    case kotlin(module: String, version: String?, apply: Bool?)
    /// A plugin by ID, written as `id("…")`. A `nil` `version` or `apply` leaves that clause out.
    case id(String, version: String?, apply: Bool?)

    /// The Kotlin JVM plugin, `kotlin("jvm")`.
    public static func kotlinJvm(version: String? = nil, apply: Bool? = nil) -> KotlinGradlePlugin {
        .kotlin(module: "jvm", version: version, apply: apply)
    }

    /// The `org.jlleitschuh.gradle.ktlint` plugin.
    public static func ktlint(version: String? = nil, apply: Bool? = nil) -> KotlinGradlePlugin {
        .id("org.jlleitschuh.gradle.ktlint", version: version, apply: apply)
    }

    func render() -> String {
        let base: String
        let version: String?
        let apply: Bool?

        switch self {
            case let .kotlin(module, pluginVersion, shouldApply):
                base = "kotlin(\(kotlinGradleStringLiteral(module)))"
                version = pluginVersion
                apply = shouldApply
            case let .id(pluginID, pluginVersion, shouldApply):
                base = "id(\(kotlinGradleStringLiteral(pluginID)))"
                version = pluginVersion
                apply = shouldApply
        }

        var parts = [base]
        if let version {
            parts.append("version \(kotlinGradleStringLiteral(version))")
        }
        if let apply {
            parts.append("apply \(apply ? "true" : "false")")
        }
        return parts.joined(separator: " ")
    }
}

/// A line in a `dependencies` block, such as `implementation("group:artifact:version")`.
public struct KotlinGradleDependency: Sendable, Equatable {
    /// The Gradle configuration, such as `implementation`. It is written verbatim.
    public let configuration: String
    /// The dependency notation. It is written as an escaped string literal, so it can't be a version catalog accessor or a
    /// `platform(…)` call.
    public let notation: String

    /// Creates a dependency in any configuration.
    public init(configuration: String, notation: String) {
        self.configuration = configuration
        self.notation = notation
    }

    /// An `implementation` dependency.
    public static func implementation(_ notation: String) -> KotlinGradleDependency {
        KotlinGradleDependency(configuration: "implementation", notation: notation)
    }

    /// A `testImplementation` dependency.
    public static func testImplementation(_ notation: String) -> KotlinGradleDependency {
        KotlinGradleDependency(configuration: "testImplementation", notation: notation)
    }

    func render() -> String {
        "\(configuration)(\(kotlinGradleStringLiteral(notation)))"
    }
}

/// An entry of `gradle.properties`.
public struct KotlinGradleProperty: Sendable, Equatable {
    /// The property name.
    public let key: String
    /// The property value.
    public let value: String

    /// Creates a property. The key and value are written as `key=value` without escaping.
    public init(_ key: String, _ value: String) {
        self.key = key
        self.value = value
    }

    func render() -> String {
        "\(key)=\(value)"
    }
}

/// Renders a `settings.gradle.kts` file.
public struct KotlinGradleSettingsEmitter: Sendable, Equatable {
    /// The `rootProject.name`.
    public let projectName: String
    /// The repositories in `pluginManagement`. An empty list leaves the block out.
    public let pluginRepositories: [KotlinGradleRepository]
    /// The repositories in `dependencyResolutionManagement`. An empty list leaves the block out, including the repositories mode.
    public let dependencyRepositories: [KotlinGradleRepository]
    /// The mode set in `dependencyResolutionManagement`.
    public let repositoriesMode: KotlinGradleRepositoriesMode

    /// Creates the settings. By default plugins come from the Plugin Portal, Maven Central and Google, dependencies come from
    /// Maven Central, and projects may not declare repositories.
    public init(
        projectName: String,
        pluginRepositories: [KotlinGradleRepository] = [.gradlePluginPortal, .mavenCentral, .google],
        dependencyRepositories: [KotlinGradleRepository] = [.mavenCentral],
        repositoriesMode: KotlinGradleRepositoriesMode = .failOnProjectRepos,
    ) {
        self.projectName = projectName
        self.pluginRepositories = pluginRepositories
        self.dependencyRepositories = dependencyRepositories
        self.repositoriesMode = repositoriesMode
    }

    /// Returns the script, without the generated-code comment.
    public func render() -> String {
        [
            pluginManagementBlock(),
            dependencyResolutionManagementBlock(),
            "rootProject.name = \(kotlinGradleStringLiteral(projectName))"
        ]
        .filter { !$0.isEmpty }
        .joined(separator: "\n\n") + "\n"
    }

    /// Returns `settings.gradle.kts` with the generated-code comment.
    public func file() -> KotlinGeneratedTextFile {
        KotlinGeneratedTextFile(
            relativePath: "settings.gradle.kts",
            contents: "\(KotlinGeneratedTextFile.managedHeader)\n\(render())",
        )
    }

    private func pluginManagementBlock() -> String {
        guard !pluginRepositories.isEmpty else {
            return ""
        }

        return """
        pluginManagement {
            repositories {
        \(indentedGradleLines(pluginRepositories.map { $0.render() }, level: 2))
            }
        }
        """
    }

    private func dependencyResolutionManagementBlock() -> String {
        guard !dependencyRepositories.isEmpty else {
            return ""
        }

        return """
        dependencyResolutionManagement {
            repositoriesMode.set(\(repositoriesMode.expression))
            repositories {
        \(indentedGradleLines(dependencyRepositories.map { $0.render() }, level: 2))
            }
        }
        """
    }
}

/// Renders a `build.gradle.kts` file.
///
/// The blocks appear in this order: plugins, group and version, repositories, JVM toolchain, dependencies, ktlint, then
/// ``extraBlocks``. Empty blocks are left out.
public struct KotlinGradleBuildFileEmitter: Sendable, Equatable {
    /// The lines of the `plugins` block.
    public let plugins: [KotlinGradlePlugin]
    /// The `group`, or `nil` to leave it out.
    public let group: String?
    /// The `version`, or `nil` to leave it out.
    public let version: String?
    /// The lines of the `repositories` block.
    public let repositories: [KotlinGradleRepository]
    /// The JDK version in `kotlin { jvmToolchain(…) }`, or `nil` to leave the block out.
    public let jvmToolchain: Int?
    /// The lines of the `dependencies` block.
    public let dependencies: [KotlinGradleDependency]
    /// The ktlint version set in a `ktlint` block, or `nil` to leave the block out. The block needs the ktlint plugin in
    /// ``plugins``.
    public let ktlintVersion: String?
    /// Kotlin DSL blocks appended verbatim, after trimming surrounding whitespace.
    public let extraBlocks: [String]

    /// Creates a build script description. By default it resolves from Maven Central with JDK 21.
    public init(
        plugins: [KotlinGradlePlugin],
        group: String? = nil,
        version: String? = nil,
        repositories: [KotlinGradleRepository] = [.mavenCentral],
        jvmToolchain: Int? = 21,
        dependencies: [KotlinGradleDependency] = [],
        ktlintVersion: String? = nil,
        extraBlocks: [String] = [],
    ) {
        self.plugins = plugins
        self.group = group
        self.version = version
        self.repositories = repositories
        self.jvmToolchain = jvmToolchain
        self.dependencies = dependencies
        self.ktlintVersion = ktlintVersion
        self.extraBlocks = extraBlocks
    }

    /// Returns the script, without the generated-code comment.
    public func render() -> String {
        (
            [
                pluginsBlock(),
                coordinatesBlock(),
                repositoriesBlock(),
                kotlinBlock(),
                dependenciesBlock(),
                ktlintBlock()
            ] + extraBlocks.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) },
        )
        .filter { !$0.isEmpty }
        .joined(separator: "\n\n") + "\n"
    }

    /// Returns `build.gradle.kts` with the generated-code comment.
    public func file() -> KotlinGeneratedTextFile {
        KotlinGeneratedTextFile(
            relativePath: "build.gradle.kts",
            contents: "\(KotlinGeneratedTextFile.managedHeader)\n\(render())",
        )
    }

    private func pluginsBlock() -> String {
        guard !plugins.isEmpty else {
            return ""
        }

        return """
        plugins {
        \(indentedGradleLines(plugins.map { $0.render() }))
        }
        """
    }

    private func coordinatesBlock() -> String {
        var lines: [String] = []
        if let group {
            lines.append("group = \(kotlinGradleStringLiteral(group))")
        }
        if let version {
            lines.append("version = \(kotlinGradleStringLiteral(version))")
        }
        return lines.joined(separator: "\n")
    }

    private func repositoriesBlock() -> String {
        guard !repositories.isEmpty else {
            return ""
        }

        return """
        repositories {
        \(indentedGradleLines(repositories.map { $0.render() }))
        }
        """
    }

    private func kotlinBlock() -> String {
        guard let jvmToolchain else {
            return ""
        }

        return """
        kotlin {
            jvmToolchain(\(jvmToolchain))
        }
        """
    }

    private func dependenciesBlock() -> String {
        guard !dependencies.isEmpty else {
            return ""
        }

        return """
        dependencies {
        \(indentedGradleLines(dependencies.map { $0.render() }))
        }
        """
    }

    private func ktlintBlock() -> String {
        guard let ktlintVersion else {
            return ""
        }

        return """
        ktlint {
            version.set(\(kotlinGradleStringLiteral(ktlintVersion)))
        }
        """
    }
}

/// Renders a `gradle.properties` file.
public struct KotlinGradlePropertiesEmitter: Sendable, Equatable {
    /// The properties, in the order they are written.
    public let properties: [KotlinGradleProperty]

    /// Creates the properties. The defaults set the Gradle daemon's JVM arguments and the official Kotlin code style.
    public init(
        properties: [KotlinGradleProperty] = [
            KotlinGradleProperty("org.gradle.jvmargs", "-Xmx2g -Dfile.encoding=UTF-8"),
            KotlinGradleProperty("kotlin.code.style", "official")
        ],
    ) {
        self.properties = properties
    }

    /// Returns one `key=value` line per property, without the generated-code comment.
    public func render() -> String {
        properties.map { $0.render() }.joined(separator: "\n") + "\n"
    }

    /// Returns `gradle.properties` with the generated-code comment.
    public func file() -> KotlinGeneratedTextFile {
        KotlinGeneratedTextFile(
            relativePath: "gradle.properties",
            contents: "# Generated code. Do not edit.\n\(render())",
        )
    }
}

/// The files of a single-project Gradle build: settings, build script, properties and optionally `.editorconfig`.
///
/// ``KotlinApiPackageGenerator`` doesn't use it. Its standalone layout writes its own multiplatform project.
public struct KotlinGradleProjectEmitter: Sendable, Equatable {
    /// Renders `settings.gradle.kts`.
    public let settings: KotlinGradleSettingsEmitter
    /// Renders `build.gradle.kts`.
    public let buildFile: KotlinGradleBuildFileEmitter
    /// Renders `gradle.properties`.
    public let gradleProperties: KotlinGradlePropertiesEmitter
    /// Renders `.editorconfig`, or `nil` to leave the file out.
    public let editorConfig: KotlinEditorConfigEmitter?

    /// Describes a Kotlin JVM project with the ktlint plugin.
    ///
    /// The defaults also declare Maven Central in the build script, while the settings fail the build on project
    /// repositories. To get a build that Gradle accepts, use ``init(settings:buildFile:gradleProperties:editorConfig:)`` and
    /// pass a build script with no repositories.
    public init(
        projectName: String,
        kotlinPluginVersion: String,
        ktlintGradlePluginVersion: String,
        group: String? = nil,
        version: String? = nil,
        ktlintVersion: String? = nil,
        jvmToolchain: Int? = 21,
        dependencies: [KotlinGradleDependency] = [],
        editorConfig: KotlinEditorConfigEmitter? = KotlinEditorConfigEmitter(),
    ) {
        settings = KotlinGradleSettingsEmitter(projectName: projectName)
        buildFile = KotlinGradleBuildFileEmitter(
            plugins: [
                .kotlinJvm(version: kotlinPluginVersion),
                .ktlint(version: ktlintGradlePluginVersion)
            ],
            group: group,
            version: version,
            jvmToolchain: jvmToolchain,
            dependencies: dependencies,
            ktlintVersion: ktlintVersion,
        )
        gradleProperties = KotlinGradlePropertiesEmitter()
        self.editorConfig = editorConfig
    }

    /// Creates a project from the emitters of its files.
    public init(
        settings: KotlinGradleSettingsEmitter,
        buildFile: KotlinGradleBuildFileEmitter,
        gradleProperties: KotlinGradlePropertiesEmitter = KotlinGradlePropertiesEmitter(),
        editorConfig: KotlinEditorConfigEmitter? = KotlinEditorConfigEmitter(),
    ) {
        self.settings = settings
        self.buildFile = buildFile
        self.gradleProperties = gradleProperties
        self.editorConfig = editorConfig
    }

    /// Returns the project files.
    public func files() -> [KotlinGeneratedTextFile] {
        var files = [
            settings.file(),
            buildFile.file(),
            gradleProperties.file()
        ]

        if let editorConfig {
            files.append(editorConfig.file())
        }

        return files
    }

    /// Writes the files under a directory, replacing existing generated files.
    ///
    /// - Throws: ``KotlinGeneratedTextFileError``, or a file system error.
    public func write(to directoryURL: URL) throws {
        for file in files() {
            try file.write(to: directoryURL)
        }
    }
}

private func indentedGradleLines(_ lines: [String], level: Int = 1) -> String {
    let indentation = String(repeating: "    ", count: level)
    return lines.map { "\(indentation)\($0)" }.joined(separator: "\n")
}

private func kotlinGradleStringLiteral(_ value: String) -> String {
    var result = "\""
    for character in value {
        switch character {
            case "\\":
                result += "\\\\"
            case "\"":
                result += "\\\""
            case "\n":
                result += "\\n"
            case "\r":
                result += "\\r"
            case "\t":
                result += "\\t"
            case "$":
                result += "\\$"
            default:
                result.append(character)
        }
    }
    result += "\""
    return result
}
