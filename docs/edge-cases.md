# Edge-case contracts

Edge-case contracts are small contracts with unusual but valid input: uncommon names, types and shapes. One command generates each of them for every target: the Swift client, Vapor, the TypeScript client with TanStack Query helpers, Express, OpenAPI, the Kotlin Multiplatform client, the Android client and Spring Boot. It then compiles the generated code, TypeScript with the strict options of `samples/tsconfig.strict.json`, and lints the OpenAPI documents. CI runs it on every pull request.

Add a contract whenever you fix a contract that did not generate, did not compile, or should have been refused.

## Run them

From the repository root:

```sh
swift run --package-path samples/cli edge-cases                         # everything
swift run --package-path samples/cli edge-cases multipartUploads        # one contract, all its targets
swift run --package-path samples/cli edge-cases vapor                   # all contracts, one target
swift run --package-path samples/cli edge-cases multipartUploads vapor  # one contract, one target
```

Name as many contracts and targets as you like. The targets are `swift`, `vapor`, `typescript`, `express`, `openapi`, `kotlin` (Kotlin Multiplatform), `android` and `spring`.

The command needs Node.js and JDK 21 or later, but no Android SDK. It installs the npm packages of `samples/typescript` and `samples/typescript-backend` when they are missing. The first run with `swift` or `vapor` builds Vapor, which takes minutes.

A check that passed is not compiled again until its generated files change, or the dependencies or the compile steps do. To compile everything again, delete `build/edge-cases/.passed`. The whole folder `build/edge-cases` takes about 1.5 GB, most of it for Vapor; delete it when you are done.

The Kotlin targets are compiled for the JVM, against the same library versions as the samples. The samples cover the Android build and the Apple frameworks.

A failure names the contract and the target, followed by the errors:

```text
✗ multipartUploads vapor
…/build/edge-cases/vapor/multipartUploads/Sources/…/UploadController.swift:12:9: error: …

63 checks, 1 failed
✗ multipartUploads vapor
```

The generated code is in `build/edge-cases/<target>/<contract>`. Git ignores it; never commit it.

## Add a contract

Add one file to `samples/cli/edge-cases/Contracts`, with a static member of `EdgeCase` that has the same name as the file. The build finds it; there is no list to update.

```swift
// samples/cli/edge-cases/Contracts/keywordNames.swift
import Foundation
import GeneratorModels

private let keywords = ApiTypeSchema.object("Keywords") {
    ApiModelProperty.string("class")
    ApiModelProperty.string("default").optional
}

extension EdgeCase {
    /// Properties named like keywords.
    static let keywordNames = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Words") {
            ApiService(name: "Lists", references: [keywords]) {
                ApiOperation.get(name: "get", path: .relative("/keywords"), response: keywords.asRef)
            }
        }
    })
}
```

- Keep a contract to one subject, so its name says what broke. Make its helper declarations `private`.
- The generated code of each contract is its own module or project, so contracts can reuse type names.
- With [API majors](https://modern-swift-dev.github.io/docs/roundtrip-generator/documentation/api-majors/), the servers serve every major, and the clients and OpenAPI use the newest one.

### Limit the targets

Leave out a target that does not support the shape, and say why in a comment:

```swift
static let decimals = EdgeCase(
    ApiPackage(…) { … },
    // The Swift client does not compile decimals yet.
    targets: .all(except: .swift),
)
```

### Switch on parts of the Kotlin clients

By default the Kotlin clients have neither a Koin module nor mocks, and a runtime of their own. Switch the optional parts on per contract:

```swift
static let restResources = EdgeCase(ApiPackage(…) { … }, kotlinFeatures: [.koinModule, .mocks])
```

- `.koinModule`: the Koin module, for `kotlin` and `android`.
- `.mocks`: the service mocks, for `kotlin` and `android`.
- `.sharedRuntime`: the client uses the runtime of another client, through `runtimePackage`, for `kotlin` and `android`.

### Expect an error

When a target must refuse the contract, give a part of the error message. The check fails if generation succeeds or fails with another error. The other targets still have to compile.

```swift
static let wideChannelData = EdgeCase(ApiPackage(…) { … }, refusals: [.express: "needs a schema binding"])
static let missingPathParameter = EdgeCase(ApiPackage(…) { … }, refusals: .everyTarget("do not match the placeholders"))
```
