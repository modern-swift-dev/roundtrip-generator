# RoundTrip Generator

Describe an API once in Swift, and generate its clients for Swift, Kotlin Multiplatform, Android, and TypeScript, its servers for Vapor, Express, and Spring Boot, and an OpenAPI document.

**[Read the documentation](https://modern-swift-dev.github.io/docs/roundtrip-generator/)** for the guides, the dependencies of each target, and the API reference.

## Install

Describe the API in a small package of its own. Add this package to it, with `GeneratorModels` and the generators that you need:

```swift title="Package.swift"
dependencies: [
    .package(url: "https://github.com/modern-swift-dev/roundtrip-generator.git", .upToNextMinor(from: "0.10.0"))
],
targets: [
    .executableTarget(
        name: "ApiGenerator",
        dependencies: [
            .product(name: "GeneratorModels", package: "roundtrip-generator"),
            .product(name: "SwiftApiGenerator", package: "roundtrip-generator")
        ]
    )
]
```

The generators run with Swift 6.4 or later, on macOS 15 or later and on Linux. A minor release before 1.0 can have breaking changes. The [migration notes](https://modern-swift-dev.github.io/docs/roundtrip-generator/documentation/migrating/) describe them.

## Use

```swift
import Foundation
import GeneratorModels
import SwiftApiGenerator

let user = ApiTypeSchema.object("User") {
    ApiModelProperty.string("name")
    ApiModelProperty.string("email").optional
}

let package = ApiPackage(name: "Example", targetDirUrl: URL(fileURLWithPath: "Generated")) {
    ApiModule(name: "Admin") {
        ApiService(name: "Users", references: [user]) {
            .get(name: "list", path: .relative("/users"), response: .array(user.asRef))
        }
    }
}

try ApiPackageGenerator(package: package).write(outputPolicy: .replaceManagedFiles)
```

`swift run` writes a Swift client with a `User` model and a function that sends `GET /users`. [Getting started](https://modern-swift-dev.github.io/docs/roundtrip-generator/documentation/getting-started/) continues from here, up to a call from an app.

The generated Swift client needs [RoundTrip](https://github.com/modern-swift-dev/roundtrip-swift). The other targets do not.

## Contribute

[Sample projects](https://modern-swift-dev.github.io/docs/roundtrip-generator/documentation/repository-samples/) has the commands that generate the samples and run the tests. A change that makes a contract generate, compile, or be refused needs an [edge-case contract](docs/edge-cases.md).

RoundTrip Generator is available under the [MIT license](LICENSE).
