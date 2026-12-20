import Foundation

public struct KotlinGeneratorOptions: Sendable, Equatable {
    public let layout: KotlinProjectLayout
    public let basePackage: String
    public let typeMappings: [KotlinTypeMapping]
    public let gradle: KotlinGradleOptions
    public let generateRuntime: Bool
    /// The package of the runtime the generated code uses: `basePackage` unless another client's runtime is shared.
    public let runtimePackage: String
    public let generateKoinModule: Bool
    /// Prefixes the Swift and Objective-C name of every declaration, such as `V1` for the client of an older API major
    /// generated next to the newest one; `nil` keeps the names unprefixed.
    public let objCNamePrefix: String?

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

    public init(
        basePackage: String = "com.example.api",
        typeMappings: [KotlinTypeMapping] = KotlinTypeMapping.defaultMappings,
        gradle: KotlinGradleOptions = .init(),
        generateRuntime: Bool = true,
        runtimePackage: String? = nil,
        generateKoinModule: Bool = true,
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
            layout: layout,
            objCNamePrefix: objCNamePrefix,
        )
    }

    public func mapping(for apiTypeName: String) -> KotlinTypeMapping? {
        typeMappings.first { $0.apiTypeName == apiTypeName }
    }
}

public struct KotlinTypeMapping: Sendable, Equatable {
    public let apiTypeName: String
    public let kotlinType: String
    public let imports: [String]

    public init(apiTypeName: String, kotlinType: String, imports: [String] = []) {
        self.apiTypeName = apiTypeName
        self.kotlinType = kotlinType
        self.imports = imports
    }

    public static let defaultMappings: [KotlinTypeMapping] = [
        .init(apiTypeName: "DateInterval", kotlinType: "DateInterval"),
        .init(apiTypeName: "LocalizedData", kotlinType: "LocalizedData"),
        .init(apiTypeName: "PagedResults", kotlinType: "PagedResults"),
        .init(apiTypeName: "PatchableValue", kotlinType: "PatchableValue")
    ]
}

public struct KotlinGradleOptions: Sendable, Equatable {
    public let projectName: String
    public let moduleName: String
    public let namespace: String?
    public let group: String
    public let version: String
    public let artifactId: String
    public let kotlinVersion: String
    public let androidGradlePluginVersion: String
    public let ktorVersion: String
    public let koinVersion: String
    public let kotlinxSerializationVersion: String
    public let kotlinxDateTimeVersion: String
    public let kotlinxCoroutinesVersion: String
    public let nativeCoroutinesVersion: String
    public let ktlintGradlePluginVersion: String
    public let ktlintVersion: String
    public let compileSdk: Int
    public let minSdk: Int
    public let jvmToolchain: Int
    public let ktlintCodeStyle: KotlinKtlintCodeStyle
    public let overwritePolicy: KotlinGeneratedFileOverwritePolicy
    /// The iOS framework the project builds for Swift apps, or `nil` to build for Android only.
    public let appleFramework: KotlinAppleFrameworkOptions?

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
        appleFramework: KotlinAppleFrameworkOptions? = nil,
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
        self.appleFramework = appleFramework
    }
}

/// An Apple target the generated project builds its iOS framework for.
public enum KotlinAppleTarget: String, Sendable, Equatable {
    case iosArm64
    case iosSimulatorArm64
}

/// The framework a generated Kotlin Multiplatform project builds for Swift apps.
public struct KotlinAppleFrameworkOptions: Sendable, Equatable {
    /// The framework's name, which Swift imports as a module.
    public let baseName: String
    public let targets: [KotlinAppleTarget]

    public init(baseName: String, targets: [KotlinAppleTarget] = [.iosArm64, .iosSimulatorArm64]) {
        self.baseName = baseName
        self.targets = targets
    }
}

public enum KotlinGeneratedFileOverwritePolicy: Sendable, Equatable {
    case replaceManagedFiles
    case neverOverwriteExisting
}

/// Controls whether generation owns project scaffolding or only generated sources.
public enum KotlinProjectLayout: Sendable, Equatable {
    case standaloneProject
    case existingProject
}
