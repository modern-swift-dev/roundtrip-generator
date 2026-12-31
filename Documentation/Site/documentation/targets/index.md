---
title: "Targets and runtime dependencies"
description: "The eight outputs, the generator of each, and what the generated code needs to run."
group: Reference
order: 1
---

# Targets and runtime dependencies

Only the generated **Swift client needs RoundTrip**. The code of every other target stands alone: its runtime is generated with it, and it only uses the libraries in this table. No generated code depends on RoundTrip Generator itself.

| Target | Library to import | Generator | Runtime dependencies |
| --- | --- | --- | --- |
| [Swift client](/docs/roundtrip-generator/documentation/swift-client/#runtime-dependencies) | `SwiftApiGenerator` | `ApiPackageGenerator` | [RoundTrip](https://github.com/modern-swift-dev/roundtrip-swift): the products `RoundTrip` and `RoundTripREST` |
| [Kotlin Multiplatform client](/docs/roundtrip-generator/documentation/kotlin-multiplatform-client/#runtime-dependencies) | `KotlinApiGenerator` | `KotlinApiPackageGenerator` | Ktor client, kotlinx.serialization, kotlinx-datetime, coroutines, Koin |
| [Android client](/docs/roundtrip-generator/documentation/android-client/#runtime-dependencies) | `KotlinAndroidApiGenerator` | `KotlinAndroidApiPackageGenerator` | Retrofit, OkHttp, kotlinx.serialization, kotlinx-datetime, coroutines, and optionally Koin |
| [TypeScript client](/docs/roundtrip-generator/documentation/typescript-client/#runtime-dependencies) | `TypeScriptApiGenerator` | `TypeScriptApiPackageGenerator` | None, or TanStack Query for the optional query helpers |
| [Vapor server](/docs/roundtrip-generator/documentation/vapor-server/#runtime-dependencies) | `SwiftVaporGenerator` | `SwiftVaporApiPackageGenerator` | Vapor |
| [Express server](/docs/roundtrip-generator/documentation/express-server/#runtime-dependencies) | `TypeScriptBackendGenerator` | `TypeScriptBackendApiPackageGenerator` | Express, Zod, lossless-json, and `ws` for message channels |
| [Spring Boot server](/docs/roundtrip-generator/documentation/spring-boot-server/#runtime-dependencies) | `KotlinSpringBootGenerator` | `KotlinSpringBootApiPackageGenerator` | Spring Boot, kotlinx.serialization, kotlinx-datetime, coroutines |
| [OpenAPI document](/docs/roundtrip-generator/documentation/openapi-document/#runtime-dependencies) | `OpenApiYamlGenerator` | `OpenApiYamlPackageGenerator` | None |

## Libraries for the contract

| Library | Contents |
| --- | --- |
| `GeneratorModels` | The types that describe a contract. Every contract imports it. |
| `GeneratorBuilder` | Small types that build the text of generated files. The generators use it. You need it only to write a generator of your own. |

## What each target writes

| Target | Standalone output |
| --- | --- |
| Swift client | Source files only |
| Kotlin Multiplatform client | A Gradle project with the runtime, models, operations, services, a Koin module, and optional mocks |
| Android client | An Android library with the runtime, models, suspend services, and optional Koin bindings and mocks |
| TypeScript client | An npm package, with optional TanStack Query helpers |
| Vapor server | A Swift package with controllers, request types, service protocols, runtime files, and optionally a manifest, a run target, and a Dockerfile |
| Express server | An npm package with routes, models, and a small application |
| Spring Boot server | A Gradle project with controllers, service interfaces, request types, runtime files, and an application class |
| OpenAPI document | One YAML file |

[Add generated code to an existing project](/docs/roundtrip-generator/documentation/existing-projects/) says what is left out when you already have a project.
