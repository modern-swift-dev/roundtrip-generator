---
title: "Roundtrip Generator"
description: "Describe an API once in Swift and generate clients, server scaffolding, and OpenAPI documentation."
---

# Roundtrip Generator

Describe an API once in Swift and generate clients, server scaffolding, and OpenAPI documentation.

[Read the API generation tutorial](/docs/roundtrip-generator/documentation/api-generation/) or [browse all API references](/docs/roundtrip-generator/documentation/).

## Generate eight output formats

- **SwiftApiGenerator**: Swift clients using RoundTrip and RoundTripREST.
- **SwiftVaporGenerator**: Vapor server projects and generated server files.
- **KotlinApiGenerator**: Kotlin Multiplatform clients.
- **KotlinAndroidApiGenerator**: Native Android clients using Retrofit and OkHttp.
- **KotlinSpringBootGenerator**: Spring Boot server projects.
- **TypeScriptApiGenerator**: TypeScript clients with optional TanStack Query helpers.
- **TypeScriptBackendGenerator**: Express 5 and Zod 4 TypeScript backend routes.
- **OpenApiYamlGenerator**: OpenAPI YAML.
- **GeneratorModels**: Shared API description types.
- **GeneratorBuilder**: Shared text-generation primitives.

## Get started

Add the package to the `Package.swift` of your generator executable:

```swift
.package(url: "https://github.com/modern-swift-dev/roundtrip-generator.git", .upToNextMinor(from: "{{version}}"))
```

Then add `GeneratorModels` and the generators you need to its target:

```swift
.product(name: "GeneratorModels", package: "roundtrip-generator"),
.product(name: "SwiftApiGenerator", package: "roundtrip-generator")
```

Minor releases before 1.0 can contain breaking changes.

Use Swift 6.4 or later on macOS 15 or later, or on Linux, for the included generator executable. The package depends on SwiftSyntax 604.0.0 or later within the 604.x release series.

Build an `ApiPackage` with `GeneratorModels`, then pass it to a generator to write output. Generated Swift clients depend on [roundtrip-swift](https://github.com/modern-swift-dev/roundtrip-swift); generated Vapor servers depend on Vapor.

The [tutorial](/docs/roundtrip-generator/documentation/api-generation/) covers all eight output formats, runtime dependencies, typed builder closures, output policies, and integration with existing projects.

## Samples and validation

The repository includes a sample executable that generates all eight formats. Run `./samples/generate.sh` from the repository root to regenerate samples, compile TypeScript, and validate OpenAPI. This command requires zsh, Swift, npm, and the `redocly` CLI.

See the [repository README](https://github.com/modern-swift-dev/roundtrip-generator/blob/main/README.md) for sample commands and platform validation requirements.

