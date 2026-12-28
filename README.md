# Roundtrip Generator

Describe an API once in Swift and generate clients, server scaffolding, and OpenAPI documentation.

Read the [published documentation](https://modern-swift-dev.github.io/docs/roundtrip-generator/) for the API generation tutorial and API references.

## Products

- `SwiftApiGenerator`: Swift clients using [RoundTrip and RoundTripREST](https://github.com/modern-swift-dev/roundtrip-swift).
- `SwiftVaporGenerator`: Vapor server projects and generated server files.
- `KotlinApiGenerator`: Kotlin Multiplatform clients.
- `KotlinAndroidApiGenerator`: native Android clients using Retrofit and OkHttp.
- `KotlinSpringBootGenerator`: Spring Boot server projects.
- `TypeScriptApiGenerator`: TypeScript clients with optional TanStack Query helpers.
- `TypeScriptBackendGenerator`: Express 5 and Zod 4 TypeScript backend routes.
- `OpenApiYamlGenerator`: OpenAPI YAML.
- `GeneratorModels`: shared API description types.
- `GeneratorBuilder`: shared text-generation primitives.

## Usage

Use Swift 6.4 or later on macOS 15 or later, or on Linux, for the included generator executable. Both platforms generate identical output, and CI builds, tests and regenerates the samples on Linux, then builds and tests the generated Swift client sample there. The package depends on SwiftSyntax 604.0.0 or later within the 604.x release series. Add this package to your executable's `Package.swift`:

```swift
.package(url: "https://github.com/modern-swift-dev/roundtrip-generator.git", .upToNextMinor(from: "0.8.0"))
```

Minor releases before 1.0 can contain breaking changes; the tutorial's [migration notes](docs/api-generation.md#migration-notes) describe them. Add the products you need to the executable target:

```swift
.product(name: "GeneratorModels", package: "roundtrip-generator"),
.product(name: "SwiftApiGenerator", package: "roundtrip-generator")
```

Build an `ApiPackage` with `GeneratorModels`, then pass it to a generator to write output. The [API generation tutorial](docs/api-generation.md) covers all eight output formats and their runtime dependencies. Generated Swift clients depend on `roundtrip-swift` 3.0.0 or later; generated Vapor servers depend on Vapor.

A small schema can use typed builder closures and default imports:

```swift
import Foundation
import GeneratorModels
import SwiftApiGenerator

let user = ApiTypeSchema.object("User") {
    ApiModelProperty.string("name")
    ApiModelProperty.string("email").optional
}

let package = ApiPackage(
    name: "Example",
    targetDirUrl: URL(fileURLWithPath: "Generated")
) {
    ApiModule(name: "Admin") {
        ApiService(name: "Users", references: [user]) {
            .get(name: "list", path: .relative("/users"), response: .array(user.asRef))
        }
    }
}

try ApiPackageGenerator(package: package).write(outputPolicy: .replaceManagedFiles)
```

Array initializers remain supported. Reuse a contract with `package.output(to:)`, inspect output with `generatedFiles()`, and add type mappings with `.mapping(...)`. Project generators provide `.standaloneProject(...)` and `.existingProject(...)` options. See the tutorial's [migration notes](docs/api-generation.md#migration-notes) for required URL properties and removal of field-selection helpers.

The sample executable generates all eight formats. Run it from the `samples` directory because output paths are relative to the working directory:

```sh
(cd samples && swift run --package-path cli cli)
```

To generate from the repository root and validate TypeScript and OpenAPI together, use:

```sh
./samples/generate.sh
```

The script requires zsh, Swift, npm, and the `redocly` CLI 2.87.0 or later (for OpenAPI 3.2). Generated output is checked in under `samples`.

To regenerate only the native Android client:

```sh
(cd samples && swift run --package-path cli cli --android-only)
```

To regenerate and exercise only the Express/Zod backend compatibility sample:

```sh
(cd samples && swift run --package-path cli cli --backend-only)
npm ci --prefix samples/typescript-backend --ignore-scripts
npm run --prefix samples/typescript-backend build
node samples/typescript-backend/test.mjs
npm ci --prefix samples/openapi-tests --ignore-scripts
node --test samples/openapi-tests/
```

The last test compares the sample's traffic with its OpenAPI document. The [TypeScript backend compatibility matrix](docs/api-generation.md#compatibility-matrix) lists the public compile and HTTP fixture for every applicable shared mapping capability and the approved URL exclusion.

## Validation

```sh
swift test
swift run --package-path samples/cli edge-cases
swift build --package-path samples/cli
swift build --package-path samples/swift-client
swift build --package-path samples/swift-vapor
swift test --package-path samples/swift-vapor-tests
swift test --package-path samples/swift-client-tests
./samples/kotlin/gradlew -p samples/kotlin build
./samples/kotlin/gradlew -p samples/kotlin-app compileAndroidMain compileKotlinIosSimulatorArm64
./samples/kotlin/gradlew -p samples/android build
./samples/kotlin/gradlew -p samples/spring build
```

Tests that build and run generated TypeScript are skipped unless you set `ROUNDTRIP_BACKEND_RUNTIME_TEST=1`, `ROUNDTRIP_TYPESCRIPT_RUNTIME_TEST=1` and `ROUNDTRIP_TSC_PATH` (the path of `tsc`). CI runs them.

The second command generates and compiles the [edge-case contracts](docs/edge-cases.md); it requires Node.js and JDK 21 or later.

The Gradle builds require JDK 25 (the Spring Boot sample uses a JDK 25 toolchain). The Android client build also requires Android SDK 37 (`ANDROID_HOME` or `local.properties`). Run `./samples/generate.sh` to also compile TypeScript and validate OpenAPI; it regenerates the sample files and HTML documentation.

## License

Roundtrip Generator is available under the MIT license. See [LICENSE](LICENSE).
