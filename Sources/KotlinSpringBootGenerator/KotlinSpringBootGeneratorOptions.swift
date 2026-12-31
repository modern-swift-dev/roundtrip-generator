import Foundation
import KotlinSupport

/// Options for the Kotlin Spring Boot server code that ``KotlinSpringBootApiPackageGenerator`` writes.
public struct KotlinSpringBootGeneratorOptions: Sendable, Equatable {
    /// Whether the output includes a Gradle project or only Kotlin sources.
    public let layout: KotlinSpringBootProjectLayout
    /// The root Kotlin package of the generated sources, such as `com.example.api`.
    ///
    /// The application class and the runtime are generated in it. Module and definition names are appended to it, and its
    /// segments become the directories under `src/main/kotlin`.
    public let basePackage: String
    /// The name of the `@SpringBootApplication` class and of its file.
    public let applicationName: String
    /// The Kotlin types that stand in for API types of the same name.
    ///
    /// The generator writes no model file for a mapped type. It references `kotlinType` instead and adds the mapping's imports.
    /// A model that the contract declares with the name of a default mapping stays; the mapping is then only for the generic type.
    public let typeMappings: [KotlinSpringBootTypeMapping]
    /// Settings for the generated Gradle project. They have no effect with ``KotlinSpringBootProjectLayout/existingProject``.
    public let gradle: KotlinSpringBootGradleOptions
    /// Whether a standalone project gets an application class with a `main` function. No application is written into an
    /// existing project.
    public let generateApplication: Bool
    /// Whether to write the server runtime into ``basePackage``. It includes the message channel runtime when the package has
    /// message channel operations.
    public let generateRuntime: Bool
    /// What to do when a file the generator is about to write already exists.
    public let overwritePolicy: KotlinSpringBootGeneratedFileOverwritePolicy
    /// The names of the models in the package that is generated.
    var modelNames: Set<String> = []

    /// Options for a complete Gradle project with an application class and the runtime.
    ///
    /// - Parameters:
    ///   - basePackage: The root Kotlin package of the generated sources.
    ///   - applicationName: The name of the application class.
    ///   - gradle: Settings for the generated Gradle project.
    public static func standaloneProject(basePackage: String = "com.example.api", applicationName: String = "GeneratedApiApplication", gradle: KotlinSpringBootGradleOptions = .init()) -> Self {
        Self(basePackage: basePackage, applicationName: applicationName, gradle: gradle)
    }

    /// Generates sources into an existing project root. The host supplies the application and Gradle dependencies.
    public static func existingProject(basePackage: String = "com.example.api") -> Self {
        Self(basePackage: basePackage, generateApplication: false, layout: .existingProject)
    }

    /// Creates options with every setting explicit. The defaults produce a standalone project with an application class and
    /// the runtime.
    ///
    /// - Parameters:
    ///   - basePackage: The root Kotlin package of the generated sources.
    ///   - applicationName: The name of the application class.
    ///   - typeMappings: The complete list of type mappings. Passing a list replaces the default mappings; use
    ///     ``mapping(_:)`` to add to them instead.
    ///   - gradle: Settings for the generated Gradle project.
    ///   - generateApplication: Whether a standalone project gets an application class.
    ///   - generateRuntime: Whether to write the server runtime.
    ///   - overwritePolicy: What to do with files that already exist.
    ///   - layout: Whether to write a Gradle project or only sources.
    public init(
        basePackage: String = "com.example.api",
        applicationName: String = "GeneratedApiApplication",
        typeMappings: [KotlinSpringBootTypeMapping] = KotlinSpringBootTypeMapping.defaultMappings,
        gradle: KotlinSpringBootGradleOptions = .init(),
        generateApplication: Bool = true,
        generateRuntime: Bool = true,
        overwritePolicy: KotlinSpringBootGeneratedFileOverwritePolicy = .replaceManagedFiles,
        layout: KotlinSpringBootProjectLayout = .standaloneProject,
    ) {
        self.layout = layout
        self.basePackage = basePackage
        self.applicationName = applicationName
        self.typeMappings = typeMappings
        self.gradle = gradle
        self.generateApplication = generateApplication
        self.generateRuntime = generateRuntime
        self.overwritePolicy = overwritePolicy
    }

    /// Adds a mapping while preserving existing mappings, replacing any mapping for the same API type.
    public func mapping(_ mapping: KotlinSpringBootTypeMapping) -> Self {
        Self(
            basePackage: basePackage,
            applicationName: applicationName,
            typeMappings: typeMappings.filter { $0.apiTypeName != mapping.apiTypeName } + [mapping],
            gradle: gradle,
            generateApplication: generateApplication,
            generateRuntime: generateRuntime,
            overwritePolicy: overwritePolicy,
            layout: layout,
        )
    }

    func mapping(for apiTypeName: String) -> KotlinSpringBootTypeMapping? {
        guard kotlinTypeMappings.mapping(for: apiTypeName) != nil else {
            return nil
        }
        return typeMappings.first { $0.apiTypeName == apiTypeName }
    }
}

/// Replaces an API type with an existing Kotlin type in the generated server code.
public struct KotlinSpringBootTypeMapping: Sendable, Equatable {
    /// The name of the API type to replace.
    public let apiTypeName: String
    /// The Kotlin type written in place of it.
    public let kotlinType: String
    /// The fully qualified names to import where the type is used.
    public let imports: [String]

    /// Creates a mapping.
    public init(apiTypeName: String, kotlinType: String, imports: [String] = []) {
        self.apiTypeName = apiTypeName
        self.kotlinType = kotlinType
        self.imports = imports
    }

    /// Mappings of `DateInterval`, `LocalizedData`, `PagedResults` and `PatchableValue` to the runtime types of the same
    /// names.
    public static let defaultMappings: [KotlinSpringBootTypeMapping] = [
        .init(apiTypeName: "DateInterval", kotlinType: "DateInterval"),
        .init(apiTypeName: "LocalizedData", kotlinType: "LocalizedData"),
        .init(apiTypeName: "PagedResults", kotlinType: "PagedResults"),
        .init(apiTypeName: "PatchableValue", kotlinType: "PatchableValue")
    ]
}

/// Settings for the Gradle project of a ``KotlinSpringBootProjectLayout/standaloneProject``: coordinates and versions.
///
/// Version strings are written into `gradle/libs.versions.toml` or the build script without validation.
public struct KotlinSpringBootGradleOptions: Sendable, Equatable {
    /// The `rootProject.name` in `settings.gradle.kts`.
    public let projectName: String
    /// The `group` of the build script.
    public let group: String
    /// The `version` of the build script.
    public let version: String
    /// The version of Spring Boot: its Gradle plugin and, through it, the dependency BOM.
    public let springBootVersion: String
    /// The version of Kotlin, its Gradle plugins and `kotlin-reflect`.
    public let kotlinVersion: String
    /// The version of `kotlinx-serialization-json`.
    public let kotlinxSerializationVersion: String
    /// The version of `kotlinx-datetime`.
    public let kotlinxDateTimeVersion: String
    /// The version of the ktlint Gradle plugin.
    public let ktlintGradlePluginVersion: String
    /// The version of ktlint that the Gradle plugin runs.
    public let ktlintVersion: String
    /// The JDK version passed to `jvmToolchain(_:)`.
    public let jvmToolchain: Int
    /// The `ktlint_code_style` written to `.editorconfig`.
    public let ktlintCodeStyle: KotlinSpringBootKtlintCodeStyle

    /// Creates Gradle settings. The defaults pin the versions the generated code is written for and use JDK 25.
    public init(
        projectName: String = "generated-api",
        group: String = "com.example",
        version: String = "1.0.0",
        springBootVersion: String = "4.2.1",
        kotlinVersion: String = "2.4.21",
        kotlinxSerializationVersion: String = "1.13.0",
        kotlinxDateTimeVersion: String = "0.9.0",
        ktlintGradlePluginVersion: String = "15.0.1",
        ktlintVersion: String = "1.8.0",
        jvmToolchain: Int = 25,
        ktlintCodeStyle: KotlinSpringBootKtlintCodeStyle = .ktlintOfficial,
    ) {
        self.projectName = projectName
        self.group = group
        self.version = version
        self.springBootVersion = springBootVersion
        self.kotlinVersion = kotlinVersion
        self.kotlinxSerializationVersion = kotlinxSerializationVersion
        self.kotlinxDateTimeVersion = kotlinxDateTimeVersion
        self.ktlintGradlePluginVersion = ktlintGradlePluginVersion
        self.ktlintVersion = ktlintVersion
        self.jvmToolchain = jvmToolchain
        self.ktlintCodeStyle = ktlintCodeStyle
    }
}

/// The code style ktlint applies to the generated project.
public enum KotlinSpringBootKtlintCodeStyle: String, Sendable, Equatable {
    /// `ktlint_official`
    case ktlintOfficial = "ktlint_official"
    /// `intellij_idea`
    case intellijIdea = "intellij_idea"
}

/// What the generator does with files that already exist in the output directory.
public enum KotlinSpringBootGeneratedFileOverwritePolicy: Sendable, Equatable {
    /// Replaces files that carry the generated-code marker and throws for any other existing file.
    ///
    /// ``KotlinSpringBootApiPackageGenerator/write()`` also deletes marked `.kt` files under the base package that it no
    /// longer generates.
    case replaceManagedFiles
    /// Throws if a destination file exists, even a generated one, and deletes nothing. Files written before the failure stay.
    case neverOverwriteExisting
}

/// Controls whether generation owns project scaffolding or only generated sources.
public enum KotlinSpringBootProjectLayout: Sendable, Equatable {
    /// Writes a Gradle project: `settings.gradle.kts`, `build.gradle.kts`, `gradle/libs.versions.toml`, `gradle.properties`,
    /// `.editorconfig` and the sources in `src/main/kotlin`.
    case standaloneProject
    /// Writes only Kotlin sources, into `src/main/kotlin` under the output directory, which is your project's root.
    case existingProject
}
