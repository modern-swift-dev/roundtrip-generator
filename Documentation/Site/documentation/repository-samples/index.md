---
title: "Sample projects"
description: "The generated projects in the repository, and the commands that generate and test them."
group: Reference
order: 7
---

# Sample projects

The repository has one contract and what every generator writes for it. Use the samples to see the output of a target before you choose it. The contract is in [`samples/cli`](https://github.com/modern-swift-dev/roundtrip-generator/tree/main/samples/cli).

It has REST resources, and a `Catalog` module whose product changed incompatibly in v2. The servers still serve v1, next to a `Meta` module without a version. The `Showcase` and `Tenant` modules have operations written by hand, nested resources, sub-operations, parameters of every kind, binary data and files, dynamic objects, enums, dictionaries, external references, event streams, and message channels.

## Where things are

### Generated projects

- `samples/swift-client/src/generated`: the Swift client, from the v2 contract.
- `samples/swift-client/src-v1/generated`: the Swift client of the catalog's v1, used next to the v2 client.
- `samples/swift-client/src-uploads/generated`: uploads with every method and response, from `samples/cli/src/Uploads.swift`. Only the tests of the Swift client use it.
- `samples/kotlin`: the Kotlin Multiplatform client, with the v1 client of the catalog in `com.example.apiv1`.
- `samples/android`: the Android client library, with the same v1 package, and tests for HTTP and content URIs.
- `samples/typescript`: the TypeScript client, with the v1 client in `src/generated/v1`.
- `samples/swift-vapor`: the Vapor server.
- `samples/typescript-backend`: the Express server. Its `src/server.ts` is written by hand.
- `samples/spring`: the Spring Boot server. Its package `com.example.wire`, which the two Kotlin clients also have, is a second contract, `samples/cli/src/Wire.swift`. Only tests use it. They send every kind of body and parameter, and compare the raw HTTP.
- `samples/openapi/v1`, `samples/openapi/v2`: the OpenAPI document of each major, and HTML made from it.
- `samples/openapi/backend`: the OpenAPI document of the Express sample.

### Written by hand

- `samples/swift-client-tests`: HTTP and WebSocket tests of the Swift client.
- `samples/swift-vapor-tests`: HTTP and WebSocket tests of the event streams and message channels in Vapor.
- `samples/kotlin-app`: an app module whose only dependency is `samples/kotlin`. It compiles if that project passes on the libraries of its public API.
- `samples/typescript-e2e`: a test where the TypeScript client talks to the Express server. It patches a user, sends parameters, and uses the message channel. It imports both builds, so neither package depends on the other.
- `samples/openapi-tests`: sends requests to the Express server, and checks them against `samples/openapi/backend`.
- `samples/parameter-cases.json`: requests, and the [parameter values](/docs/roundtrip-generator/documentation/values-on-the-wire/#parameters) read from them. The tests of all three servers run it.
- `samples/agreement-cases.json`: bodies with [fixed boolean values](/docs/roundtrip-generator/documentation/rest-resources/#patch-only-what-changes), and the status that every server answers. The tests of all three servers run it.
- `samples/path-cases.json`: the request of each operation with special characters in its [path](/docs/roundtrip-generator/documentation/paths/#text-in-a-path). The tests of every server and client run it.
- `samples/documentation`: compiles the Swift samples of these guides.

## Generate the samples

Paths are relative to the working directory, so run the generator from `samples`:

```sh
(cd samples && swift run --package-path cli cli)
```

Add `--android-only` to generate only the Android client, or `--backend-only` for only the Express server.

To generate everything from the root of the repository, and also compile the TypeScript and check the OpenAPI documents, run:

```sh
./samples/generate.sh
```

The script needs zsh, Swift, npm, and Redocly CLI 2.87.0 or later. It also writes the HTML documentation again.

The output is the same on macOS and Linux. CI generates the samples again, and fails if they differ from the committed ones.

## Build and test the samples

```sh
swift build --package-path samples/cli
swift build --package-path samples/swift-client
swift test --package-path samples/swift-client-tests
swift build --package-path samples/swift-vapor
swift test --package-path samples/swift-vapor-tests
./samples/kotlin/gradlew -p samples/kotlin build
./samples/kotlin/gradlew -p samples/kotlin-app compileAndroidMain compileKotlinIosSimulatorArm64
./samples/kotlin/gradlew -p samples/android build
./samples/kotlin/gradlew -p samples/spring build
```

The Gradle builds need JDK 25. The Android sample also needs Android SDK 37, from `ANDROID_HOME` or `local.properties`.

### Test the Express server

```sh
(cd samples && swift run --package-path cli cli --backend-only)
npm ci --prefix samples/typescript-backend --ignore-scripts
npm run --prefix samples/typescript-backend build
node samples/typescript-backend/test.mjs
npm ci --prefix samples/openapi-tests --ignore-scripts
node --test samples/openapi-tests/
```

The last command compares the traffic of the server with its OpenAPI document.

## Test the generators

```sh
swift test
swift run --package-path samples/cli edge-cases
python3 Scripts/test-documentation-samples.py
```

The second command generates and compiles the [edge-case contracts](/docs/roundtrip-generator/documentation/edge-cases/#how-they-are-tested). It needs Node.js, and JDK 21 or later. The last one compiles the samples of these guides, and generates every contract in them for all targets.

`swift test` skips the tests that build and run generated TypeScript, because they install npm packages. To run them, install the TypeScript compiler and set three variables:

```sh
npm ci --prefix samples/typescript --ignore-scripts
ROUNDTRIP_BACKEND_RUNTIME_TEST=1 ROUNDTRIP_TYPESCRIPT_RUNTIME_TEST=1 \
ROUNDTRIP_TSC_PATH="$PWD/samples/typescript/node_modules/.bin/tsc" \
swift test --filter 'TypeScript(Api|Backend)GeneratorTests'
```

They compile with strict options of TypeScript 7, and send HTTP requests to the generated servers.
