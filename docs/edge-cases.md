# Edge-case contracts

Edge-case contracts are small contracts with unusual but valid input: uncommon names, types and shapes. One command generates each of them for the Swift client, Vapor, the TypeScript client with TanStack Query helpers, Express and OpenAPI. It then compiles the generated code and lints the OpenAPI documents. CI runs it on every pull request.

Add a contract whenever you fix a contract that did not generate, did not compile, or should have been refused.

## Run them

From the repository root:

```sh
swift run --package-path samples/cli edge-cases                         # everything
swift run --package-path samples/cli edge-cases multipartUploads        # one contract, all its targets
swift run --package-path samples/cli edge-cases vapor                   # all contracts, one target
swift run --package-path samples/cli edge-cases multipartUploads vapor  # one contract, one target
```

Name as many contracts and targets as you like. The targets are `swift`, `vapor`, `typescript`, `express` and `openapi`.

The command needs Node.js, and installs the npm packages of `samples/typescript` and `samples/typescript-backend` when they are missing. The first run builds Vapor, which takes minutes. Later runs only compile what changed. While you work on one target, name it: only `swift` and `vapor` need the Swift build.

A failure names the contract and the target, followed by the errors:

```text
✗ multipartUploads vapor
…/build/edge-cases/vapor/multipartUploads/Sources/…/UploadController.swift:12:9: error: …

39 checks, 1 failed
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
- With [API majors](api-generation.md#api-majors), the servers serve every major, and the clients and OpenAPI use the newest one.

### Limit the targets

Leave out a target that does not support the shape, and say why in a comment:

```swift
static let dateParameters = EdgeCase(
    ApiPackage(…) { … },
    // The Swift client does not compile date parameters yet.
    targets: [.vapor, .typescript, .express, .openapi],
)
```

### Expect an error

When a target must refuse the contract, give a part of the error message. The check fails if generation succeeds or fails with another error. The other targets still have to compile.

```swift
static let wideChannelData = EdgeCase(ApiPackage(…) { … }, refusals: [.express: "needs a schema binding"])
static let missingPathParameter = EdgeCase(ApiPackage(…) { … }, refusals: .everyTarget("do not match the placeholders"))
```
