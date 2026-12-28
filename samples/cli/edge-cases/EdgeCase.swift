import Foundation
import GeneratorModels
import TypeScriptApiGenerator

/// An unusual but valid contract that every target must generate working code for, or refuse with a known error.
///
/// Each one is a static member in its own file in `Contracts`, named like the file.
struct EdgeCase {
    let package: ApiPackage
    /// The package that supplies the contract's `commonReferences` and `referencedModules`. The Kotlin targets generate it too.
    let supplier: ApiPackage?
    /// The targets whose output is compiled.
    let targets: Set<Target>
    /// The targets that must refuse the contract, each with a part of the expected error.
    let refusals: [Target: String]
    /// The optional parts of the Kotlin clients to generate.
    let kotlinFeatures: Set<KotlinFeature>
    /// The base package of the generated Kotlin code.
    let kotlinBasePackage: String
    /// The type mappings of the TypeScript client, besides the default ones.
    let typeScriptMappings: [TypeScriptTypeMapping]

    /// - Parameters:
    ///   - package: The contract, with the `targetDirUrl` ``Foundation/URL/unused``.
    ///   - supplier: The package that supplies the contract's `commonReferences` and `referencedModules`, without operations. Only
    ///     the Kotlin targets generate it too.
    ///   - targets: The targets the contract is for. Say in a comment why a target is left out.
    ///   - refusals: The targets that must refuse the contract, whether or not `targets` has them, and a part of their error.
    ///   - kotlinFeatures: The optional parts of the Kotlin clients to generate.
    ///   - kotlinBasePackage: The base package of the generated Kotlin code.
    ///   - typeScriptMappings: The type mappings of the TypeScript client, besides the default ones.
    init(
        _ package: ApiPackage,
        supplier: ApiPackage? = nil,
        targets: Set<Target> = Set(Target.allCases),
        refusals: [Target: String] = [:],
        kotlinFeatures: Set<KotlinFeature> = [],
        kotlinBasePackage: String = "com.example.api",
        typeScriptMappings: [TypeScriptTypeMapping] = [],
    ) {
        self.package = package
        self.supplier = supplier
        self.targets = targets.subtracting(refusals.keys)
        self.refusals = refusals
        self.kotlinFeatures = kotlinFeatures
        self.kotlinBasePackage = kotlinBasePackage
        self.typeScriptMappings = typeScriptMappings
    }
}

extension URL {
    /// The `targetDirUrl` of every contract. The harness does not use it.
    static let unused = URL(fileURLWithPath: "/unused")
}

/// What a contract is generated for.
enum Target: String, CaseIterable {
    case swift
    case vapor
    case typescript
    case express
    case openapi
    /// The Kotlin Multiplatform client.
    case kotlin
    /// The native Android client.
    case android
    /// The Spring Boot server.
    case spring
}

extension Set<Target> {
    /// Every target except these.
    static func all(except excluded: Target...) -> Self {
        Set(Target.allCases).subtracting(excluded)
    }
}

/// An optional part of the generated Kotlin clients.
enum KotlinFeature {
    /// The Koin module, for Kotlin Multiplatform and Android.
    case koinModule
    /// The service mocks, for Kotlin Multiplatform and Android.
    case mocks
    /// A client without a runtime of its own, which uses the runtime of another client, for Kotlin Multiplatform and Android.
    case sharedRuntime
}

extension [Target: String] {
    /// Every target must refuse the contract with this error.
    static func everyTarget(_ error: String) -> Self {
        Dictionary(uniqueKeysWithValues: Target.allCases.map { ($0, error) })
    }
}

/// One contract generated for one target.
struct Check: Hashable, CustomStringConvertible {
    let contract: String
    let target: Target

    var description: String {
        "\(contract) \(target)"
    }

    /// The Swift module of the generated code. Every contract has its own, so contracts cannot affect each other.
    var moduleName: String {
        "\(contract)_\(target)"
    }

    /// The directory of the generated files, relative to the output directory.
    var path: String {
        "\(target)/\(contract)"
    }
}
