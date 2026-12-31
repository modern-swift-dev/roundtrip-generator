import Foundation
@_exported import KotlinSupport

/// Options for the Android client that ``KotlinAndroidApiPackageGenerator`` writes.
public struct KotlinAndroidGeneratorOptions: Sendable, Equatable {
    /// Whether the output includes a Gradle project or only Kotlin sources.
    public let layout: KotlinAndroidProjectLayout
    /// The root Kotlin package of the generated sources, such as `com.example.api`.
    ///
    /// Module and definition names are appended to it, and its segments become the directories under `src/main/kotlin`.
    public let basePackage: String
    /// The Kotlin types that stand in for API types of the same name.
    ///
    /// The generator writes no model file for a mapped type. It references `kotlinType` instead and adds the mapping's imports.
    /// A model that the contract declares with the name of a default mapping stays; the mapping is then only for the generic type.
    public internal(set) var typeMappings: [KotlinAndroidTypeMapping]
    /// Settings for the generated Gradle project. With ``KotlinAndroidProjectLayout/existingProject``, only
    /// ``KotlinAndroidGradleOptions/overwritePolicy`` is used.
    public let gradle: KotlinAndroidGradleOptions
    /// Whether to write `ApiRuntime.kt`, the client runtime, into ``basePackage``.
    public let generateRuntime: Bool
    /// The package of the runtime the generated code uses: `basePackage` unless another client's runtime is shared.
    public let runtimePackage: String
    /// Whether to write `ApiKoinModule.kt`, which declares an `apiKoinModule(...)` function that registers the generated
    /// services with Koin. A generated Gradle project depends on Koin only when this is `true`.
    ///
    /// With ``generateRuntime`` the function also builds the `RestClient` from an `OkHttpClient` and providers you pass in.
    /// Without it, the function takes an existing `RestClient`.
    public let generateKoinModule: Bool
    /// Whether to write `ApiModulesMocks.kt`, mock implementations of the generated API interfaces, into the `testing`
    /// subpackage of ``basePackage``. The file is part of the main source set.
    public let generateMocks: Bool

    /// Options for a complete Gradle project with the runtime, without a Koin module or mocks.
    ///
    /// - Parameters:
    ///   - basePackage: The root Kotlin package of the generated sources.
    ///   - gradle: Settings for the generated Gradle project.
    public static func standaloneProject(basePackage: String = "com.example.api", gradle: KotlinAndroidGradleOptions = .init()) -> Self {
        Self(basePackage: basePackage, gradle: gradle)
    }

    /// Generates sources into an existing module root. The host supplies Gradle configuration and dependencies.
    ///
    /// Pass `runtimePackage` to use the runtime of another client generated into the same module, such as the client
    /// of another API major: this client then generates no runtime of its own.
    public static func existingProject(basePackage: String = "com.example.api", generateKoinModule: Bool = false, runtimePackage: String? = nil) -> Self {
        Self(
            basePackage: basePackage,
            generateRuntime: runtimePackage == nil,
            runtimePackage: runtimePackage,
            generateKoinModule: generateKoinModule,
            layout: .existingProject,
        )
    }

    /// Creates options with every setting explicit. The defaults produce a standalone project with the runtime, without a
    /// Koin module or mocks.
    ///
    /// - Parameters:
    ///   - basePackage: The root Kotlin package of the generated sources.
    ///   - typeMappings: The complete list of type mappings. Passing a list replaces the default mappings; use
    ///     ``mapping(_:)`` to add to them instead.
    ///   - gradle: Settings for the generated Gradle project.
    ///   - generateRuntime: Whether to write the client runtime into `basePackage`.
    ///   - runtimePackage: The package of the runtime the generated code imports. `nil` means `basePackage`. Set it to another
    ///     package only when `generateRuntime` is `false`, or generation throws.
    ///   - generateKoinModule: Whether to write `ApiKoinModule.kt`.
    ///   - generateMocks: Whether to write `ApiModulesMocks.kt`.
    ///   - layout: Whether to write a Gradle project or only sources.
    public init(
        basePackage: String = "com.example.api",
        typeMappings: [KotlinAndroidTypeMapping] = KotlinAndroidTypeMapping.defaultMappings,
        gradle: KotlinAndroidGradleOptions = .init(),
        generateRuntime: Bool = true,
        runtimePackage: String? = nil,
        generateKoinModule: Bool = false,
        generateMocks: Bool = false,
        layout: KotlinAndroidProjectLayout = .standaloneProject,
    ) {
        self.layout = layout
        self.basePackage = basePackage
        self.typeMappings = typeMappings
        self.gradle = gradle
        self.generateRuntime = generateRuntime
        self.runtimePackage = runtimePackage ?? basePackage
        self.generateKoinModule = generateKoinModule
        self.generateMocks = generateMocks
    }

    /// Adds a mapping while preserving existing mappings, replacing any mapping for the same API type.
    public func mapping(_ mapping: KotlinAndroidTypeMapping) -> Self {
        Self(
            basePackage: basePackage,
            typeMappings: typeMappings.filter { $0.apiTypeName != mapping.apiTypeName } + [mapping],
            gradle: gradle,
            generateRuntime: generateRuntime,
            runtimePackage: runtimePackage,
            generateKoinModule: generateKoinModule,
            generateMocks: generateMocks,
            layout: layout,
        )
    }

    /// Returns the type mapping for an API type name, or `nil` if the type isn't mapped.
    public func mapping(for apiTypeName: String) -> KotlinAndroidTypeMapping? {
        typeMappings.mapping(for: apiTypeName)
    }
}

/// Settings for the Gradle project of a ``KotlinAndroidProjectLayout/standaloneProject``: coordinates, versions and Android
/// SDK levels.
///
/// Version strings are written into `gradle/libs.versions.toml` or the module build script without validation.
public struct KotlinAndroidGradleOptions: Sendable, Equatable {
    /// The `rootProject.name` in `settings.gradle.kts`.
    public let projectName: String
    /// The name of the library module: its directory and the path `settings.gradle.kts` includes.
    public let moduleName: String
    /// The Android namespace of the library. `nil` uses the base package.
    public let namespace: String?
    /// The `group` of the module, used by its Maven publication.
    public let group: String
    /// The `version` of the module, used by its Maven publication.
    public let version: String
    /// The `artifactId` of the `release` Maven publication.
    public let artifactId: String
    /// The version of the Kotlin Gradle plugin and the serialization plugin.
    public let kotlinVersion: String
    /// The version of the Android Gradle plugin.
    public let androidGradlePluginVersion: String
    /// The version of Retrofit.
    public let retrofitVersion: String
    /// The version of OkHttp and of MockWebServer, which the unit tests depend on.
    public let okHttpVersion: String
    /// The version of the Koin BOM. Written only when a Koin module is generated.
    public let koinVersion: String
    /// The version of `kotlinx-serialization-json`.
    public let kotlinxSerializationVersion: String
    /// The version of `kotlinx-datetime`.
    public let kotlinxDateTimeVersion: String
    /// The version of `kotlinx-coroutines`.
    public let kotlinxCoroutinesVersion: String
    /// The version of Robolectric, a unit test dependency.
    public let robolectricVersion: String
    /// The version of JUnit 4, a unit test dependency.
    public let junitVersion: String
    /// The version of `desugar_jdk_libs`, used for core library desugaring.
    public let desugarJdkLibsVersion: String
    /// The version of the ktlint Gradle plugin.
    public let ktlintGradlePluginVersion: String
    /// The version of ktlint that the Gradle plugin runs.
    public let ktlintVersion: String
    /// The Android `compileSdk` API level.
    public let compileSdk: Int
    /// The Android `minSdk` API level.
    public let minSdk: Int
    /// The JDK version passed to `jvmToolchain(_:)`. The Java source and target compatibility stay at 17.
    public let jvmToolchain: Int
    /// The `ktlint_code_style` written to `.editorconfig`.
    public let ktlintCodeStyle: KotlinAndroidKtlintCodeStyle
    /// What to do when a file the generator is about to write already exists.
    public let overwritePolicy: KotlinAndroidGeneratedFileOverwritePolicy

    /// Creates Gradle settings. The defaults pin the library versions the generated code is written for.
    public init(
        projectName: String = "generated-api",
        moduleName: String = "generated-api",
        namespace: String? = nil,
        group: String = "com.example",
        version: String = "1.0.0",
        artifactId: String = "generated-api",
        kotlinVersion: String = "2.4.21",
        androidGradlePluginVersion: String = "9.5.3",
        retrofitVersion: String = "3.0.0",
        okHttpVersion: String = "5.5.1",
        koinVersion: String = "4.2.2",
        kotlinxSerializationVersion: String = "1.13.0",
        kotlinxDateTimeVersion: String = "0.9.0",
        kotlinxCoroutinesVersion: String = "1.11.0",
        robolectricVersion: String = "4.18.1",
        junitVersion: String = "4.13.2",
        desugarJdkLibsVersion: String = "2.1.5",
        ktlintGradlePluginVersion: String = "15.0.1",
        ktlintVersion: String = "1.8.0",
        compileSdk: Int = 37,
        minSdk: Int = 23,
        jvmToolchain: Int = 21,
        ktlintCodeStyle: KotlinAndroidKtlintCodeStyle = .ktlintOfficial,
        overwritePolicy: KotlinAndroidGeneratedFileOverwritePolicy = .replaceManagedFiles,
    ) {
        self.projectName = projectName
        self.moduleName = moduleName
        self.namespace = namespace
        self.group = group
        self.version = version
        self.artifactId = artifactId
        self.kotlinVersion = kotlinVersion
        self.androidGradlePluginVersion = androidGradlePluginVersion
        self.retrofitVersion = retrofitVersion
        self.okHttpVersion = okHttpVersion
        self.koinVersion = koinVersion
        self.kotlinxSerializationVersion = kotlinxSerializationVersion
        self.kotlinxDateTimeVersion = kotlinxDateTimeVersion
        self.kotlinxCoroutinesVersion = kotlinxCoroutinesVersion
        self.robolectricVersion = robolectricVersion
        self.junitVersion = junitVersion
        self.desugarJdkLibsVersion = desugarJdkLibsVersion
        self.ktlintGradlePluginVersion = ktlintGradlePluginVersion
        self.ktlintVersion = ktlintVersion
        self.compileSdk = compileSdk
        self.minSdk = minSdk
        self.jvmToolchain = jvmToolchain
        self.ktlintCodeStyle = ktlintCodeStyle
        self.overwritePolicy = overwritePolicy
    }
}

/// What the generator does with files that already exist in the output directory.
public enum KotlinAndroidGeneratedFileOverwritePolicy: Sendable, Equatable {
    /// Replaces files that carry the generated-code marker and throws for any other existing file.
    ///
    /// ``KotlinAndroidApiPackageGenerator/write()`` also deletes marked `.kt` files under the base package that it no longer
    /// generates.
    case replaceManagedFiles
    /// Throws if a destination file exists, even a generated one, and deletes nothing. Files written before the failure stay.
    case neverOverwriteExisting
}

/// Controls whether generation owns project scaffolding or only generated sources.
public enum KotlinAndroidProjectLayout: Sendable, Equatable {
    /// Writes a Gradle project: `settings.gradle.kts`, the root and module build scripts, `gradle/libs.versions.toml`,
    /// `gradle.properties`, the wrapper properties, `.editorconfig`, the Android manifest and the sources in
    /// `<moduleName>/src/main/kotlin`.
    case standaloneProject
    /// Writes only Kotlin sources, into `src/main/kotlin` under the output directory, which is your module's root.
    case existingProject
}

// The types the Kotlin Multiplatform and Android generators share.

/// The type mapping shared with the Kotlin Multiplatform generator.
public typealias KotlinAndroidTypeMapping = KotlinTypeMapping
/// The ktlint code style shared with the Kotlin Multiplatform generator.
public typealias KotlinAndroidKtlintCodeStyle = KotlinKtlintCodeStyle
/// The ktlint rule override shared with the Kotlin Multiplatform generator.
public typealias KotlinAndroidKtlintRuleOverride = KotlinKtlintRuleOverride
/// The `.editorconfig` property shared with the Kotlin Multiplatform generator.
public typealias KotlinAndroidEditorConfigProperty = KotlinEditorConfigProperty
/// The `.editorconfig` section shared with the Kotlin Multiplatform generator.
public typealias KotlinAndroidEditorConfigSection = KotlinEditorConfigSection
/// The `.editorconfig` renderer shared with the Kotlin Multiplatform generator.
public typealias KotlinAndroidEditorConfigEmitter = KotlinEditorConfigEmitter
