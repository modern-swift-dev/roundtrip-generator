import Foundation
@_exported import KotlinSupport

/// Options for the Kotlin Multiplatform client that ``KotlinApiPackageGenerator`` writes.
public struct KotlinGeneratorOptions: Sendable, Equatable {
    /// Whether the output includes a Gradle project or only Kotlin sources.
    public let layout: KotlinProjectLayout
    /// The root Kotlin package of the generated sources, such as `com.example.api`.
    ///
    /// Module and definition names are appended to it, and its segments become the directories under
    /// `src/commonMain/kotlin`.
    public let basePackage: String
    /// The Kotlin types that stand in for API types of the same name.
    ///
    /// The generator writes no model file for a mapped type. It references `kotlinType` instead and adds the mapping's imports.
    /// A model that the contract declares with the name of a default mapping stays; the mapping is then only for the generic type.
    public internal(set) var typeMappings: [KotlinTypeMapping]
    /// Settings for the generated Gradle project. With ``KotlinProjectLayout/existingProject``, only
    /// ``KotlinGradleOptions/overwritePolicy`` is used.
    public let gradle: KotlinGradleOptions
    /// Whether to write `ApiRuntime.kt`, the client runtime, into ``basePackage``.
    public let generateRuntime: Bool
    /// The package of the runtime the generated code uses: `basePackage` unless another client's runtime is shared.
    public let runtimePackage: String
    /// Whether to write `ApiKoinModule.kt`, which declares an `apiKoinModule(...)` function that registers the generated
    /// services with Koin.
    ///
    /// With ``generateRuntime`` the function also builds the `RestClient` from an `HttpClient` and providers you pass in.
    /// Without it, the function takes an existing `RestClient`.
    public let generateKoinModule: Bool
    /// Whether to write `ApiModulesMocks.kt`, with a mock of every generated service, into the `testing` package below
    /// ``basePackage``.
    public let generateMocks: Bool
    /// Prefixes the Swift and Objective-C name of every declaration, such as `V1` for the client of an older API major
    /// generated next to the newest one; `nil` keeps the names unprefixed.
    public let objCNamePrefix: String?

    /// Options for a complete Gradle project, including the runtime and the Koin module, without mocks.
    ///
    /// - Parameters:
    ///   - basePackage: The root Kotlin package of the generated sources.
    ///   - gradle: Settings for the generated Gradle project.
    public static func standaloneProject(basePackage: String = "com.example.api", gradle: KotlinGradleOptions = .init()) -> Self {
        Self(basePackage: basePackage, gradle: gradle)
    }

    /// Generates sources into an existing module root. The host supplies Gradle configuration and dependencies.
    ///
    /// Pass `runtimePackage` to use the runtime of another client generated into the same module, such as the client
    /// of another API major: this client then generates no runtime of its own.
    public static func existingProject(
        basePackage: String = "com.example.api",
        generateKoinModule: Bool = false,
        runtimePackage: String? = nil,
        objCNamePrefix: String? = nil,
    ) -> Self {
        Self(
            basePackage: basePackage,
            generateRuntime: runtimePackage == nil,
            runtimePackage: runtimePackage,
            generateKoinModule: generateKoinModule,
            layout: .existingProject,
            objCNamePrefix: objCNamePrefix,
        )
    }

    /// Creates options with every setting explicit. The defaults produce a standalone project with the runtime and the Koin
    /// module.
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
    ///   - objCNamePrefix: A prefix for the Swift and Objective-C names of the generated declarations.
    public init(
        basePackage: String = "com.example.api",
        typeMappings: [KotlinTypeMapping] = KotlinTypeMapping.defaultMappings,
        gradle: KotlinGradleOptions = .init(),
        generateRuntime: Bool = true,
        runtimePackage: String? = nil,
        generateKoinModule: Bool = true,
        generateMocks: Bool = false,
        layout: KotlinProjectLayout = .standaloneProject,
        objCNamePrefix: String? = nil,
    ) {
        self.layout = layout
        self.basePackage = basePackage
        self.typeMappings = typeMappings
        self.gradle = gradle
        self.generateRuntime = generateRuntime
        self.runtimePackage = runtimePackage ?? basePackage
        self.generateKoinModule = generateKoinModule
        self.generateMocks = generateMocks
        self.objCNamePrefix = objCNamePrefix
    }

    /// Adds a mapping while preserving existing mappings, replacing any mapping for the same API type.
    public func mapping(_ mapping: KotlinTypeMapping) -> Self {
        Self(
            basePackage: basePackage,
            typeMappings: typeMappings.filter { $0.apiTypeName != mapping.apiTypeName } + [mapping],
            gradle: gradle,
            generateRuntime: generateRuntime,
            runtimePackage: runtimePackage,
            generateKoinModule: generateKoinModule,
            generateMocks: generateMocks,
            layout: layout,
            objCNamePrefix: objCNamePrefix,
        )
    }

    /// Returns the type mapping for an API type name, or `nil` if the type isn't mapped.
    public func mapping(for apiTypeName: String) -> KotlinTypeMapping? {
        typeMappings.mapping(for: apiTypeName)
    }
}

/// Settings for the Gradle project of a ``KotlinProjectLayout/standaloneProject``: coordinates, versions, Android SDK levels
/// and the iOS framework.
///
/// Version strings are written into `gradle/libs.versions.toml` or the module build script without validation.
public struct KotlinGradleOptions: Sendable, Equatable {
    /// The `rootProject.name` in `settings.gradle.kts`.
    public let projectName: String
    /// The name of the library module: its directory and the path `settings.gradle.kts` includes.
    public let moduleName: String
    /// The Android namespace of the library. `nil` uses the base package.
    public let namespace: String?
    /// The `group` of the module build script.
    public let group: String
    /// The `version` of the module build script.
    public let version: String
    /// The artifact ID of the library. The generated Gradle files don't currently use it.
    public let artifactId: String
    /// The version of Kotlin and its Gradle plugins.
    public let kotlinVersion: String
    /// The version of the Android Gradle plugin.
    public let androidGradlePluginVersion: String
    /// The version of the Ktor client, and of the Ktor server artifacts the version catalog declares for host tests.
    public let ktorVersion: String
    /// The version of the Koin BOM. The module depends on Koin whether or not a Koin module is generated.
    public let koinVersion: String
    /// The version of `kotlinx-serialization-json`.
    public let kotlinxSerializationVersion: String
    /// The version of `kotlinx-datetime`.
    public let kotlinxDateTimeVersion: String
    /// The version of `kotlinx-coroutines`.
    public let kotlinxCoroutinesVersion: String
    /// The version of the KMP-NativeCoroutines Gradle plugin, which exposes the services' `suspend` functions and flows to Swift.
    public let nativeCoroutinesVersion: String
    /// The version of the ktlint Gradle plugin.
    public let ktlintGradlePluginVersion: String
    /// The version of ktlint that the Gradle plugin runs.
    public let ktlintVersion: String
    /// The Android `compileSdk` API level.
    public let compileSdk: Int
    /// The Android `minSdk` API level.
    public let minSdk: Int
    /// The JDK version passed to `jvmToolchain(_:)`.
    public let jvmToolchain: Int
    /// The `ktlint_code_style` written to `.editorconfig`.
    public let ktlintCodeStyle: KotlinKtlintCodeStyle
    /// What to do when a file the generator is about to write already exists.
    public let overwritePolicy: KotlinGeneratedFileOverwritePolicy
    /// The name of the iOS framework the project builds, which Swift imports as a module.
    public let iosFrameworkName: String

    /// Creates Gradle settings. The defaults pin the library versions the generated code is written for.
    ///
    /// `iosFrameworkName` must be an ASCII identifier, or generating a standalone project throws.
    public init(
        projectName: String = "generated-api",
        moduleName: String = "generated-api",
        namespace: String? = nil,
        group: String = "com.example",
        version: String = "1.0.0",
        artifactId: String = "generated-api",
        kotlinVersion: String = "2.4.21",
        androidGradlePluginVersion: String = "9.5.3",
        ktorVersion: String = "3.6.3",
        koinVersion: String = "4.2.2",
        kotlinxSerializationVersion: String = "1.13.0",
        kotlinxDateTimeVersion: String = "0.9.0",
        kotlinxCoroutinesVersion: String = "1.11.0",
        nativeCoroutinesVersion: String = "1.0.7",
        ktlintGradlePluginVersion: String = "15.0.1",
        ktlintVersion: String = "1.8.0",
        compileSdk: Int = 37,
        minSdk: Int = 23,
        jvmToolchain: Int = 21,
        ktlintCodeStyle: KotlinKtlintCodeStyle = .ktlintOfficial,
        overwritePolicy: KotlinGeneratedFileOverwritePolicy = .replaceManagedFiles,
        iosFrameworkName: String = "Api",
    ) {
        self.projectName = projectName
        self.moduleName = moduleName
        self.namespace = namespace
        self.group = group
        self.version = version
        self.artifactId = artifactId
        self.kotlinVersion = kotlinVersion
        self.androidGradlePluginVersion = androidGradlePluginVersion
        self.ktorVersion = ktorVersion
        self.koinVersion = koinVersion
        self.kotlinxSerializationVersion = kotlinxSerializationVersion
        self.kotlinxDateTimeVersion = kotlinxDateTimeVersion
        self.kotlinxCoroutinesVersion = kotlinxCoroutinesVersion
        self.nativeCoroutinesVersion = nativeCoroutinesVersion
        self.ktlintGradlePluginVersion = ktlintGradlePluginVersion
        self.ktlintVersion = ktlintVersion
        self.compileSdk = compileSdk
        self.minSdk = minSdk
        self.jvmToolchain = jvmToolchain
        self.ktlintCodeStyle = ktlintCodeStyle
        self.overwritePolicy = overwritePolicy
        self.iosFrameworkName = iosFrameworkName
    }
}

/// What a generator does with files that already exist in the output directory.
public enum KotlinGeneratedFileOverwritePolicy: Sendable, Equatable {
    /// Replaces files that carry the generated-code marker and throws for any other existing file.
    ///
    /// ``KotlinApiPackageGenerator/write()`` also deletes marked `.kt` files under the base package that it no longer generates.
    case replaceManagedFiles
    /// Throws if a destination file exists, even a generated one, and deletes nothing. Files written before the failure stay.
    case neverOverwriteExisting
}

/// Controls whether generation owns project scaffolding or only generated sources.
public enum KotlinProjectLayout: Sendable, Equatable {
    /// Writes a Gradle project: `settings.gradle.kts`, the root and module build scripts, `gradle/libs.versions.toml`,
    /// `gradle.properties`, `.editorconfig` and the sources in `<moduleName>/src/commonMain/kotlin`.
    case standaloneProject
    /// Writes only Kotlin sources, into `src/commonMain/kotlin` under the output directory, which is your module's root.
    case existingProject
}
