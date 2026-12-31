---
title: "Getting started"
description: "Go from an empty package to a generated Swift client, and call an operation with it."
group: Start
---

# Getting started

Describe one operation, generate a Swift client for it, and call it. You end up with two packages side by side: one that generates, and one that your app uses.

```text
Example/
  api-generator/    describes the API and writes the client
  Api/              the generated client, with a manifest that you own
```

## Create the generator package

```sh
mkdir -p Example/api-generator/Sources/ApiGenerator
cd Example/api-generator
```

Add a manifest. The generator is a command-line program that uses two products: `GeneratorModels` to describe the API, and `SwiftApiGenerator` to write the client.

```swift title="Package.swift"
// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "api-generator",
    platforms: [
        .macOS(.v15)
    ],
    dependencies: [
        .package(
            url: "https://github.com/modern-swift-dev/roundtrip-generator.git",
            .upToNextMinor(from: "{{version}}")
        )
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
)
```

To use a checkout on your disk instead, write `.package(path: "../roundtrip-generator")`.

Keep `.upToNextMinor`: before 1.0, a minor release can change generated code. [Migrate to a new release](/docs/roundtrip-generator/documentation/migrating/) lists what changes.

## Describe the API

Put the contract in `Sources/ApiGenerator/main.swift`. It has one model and one operation:

```swift title="main.swift"
import Foundation
import GeneratorModels
import SwiftApiGenerator

let product = ApiTypeSchema.object("Product") {
    ApiModelProperty.string("title")
    ApiModelProperty.string("description").optional
}

let products = ApiService(name: "Products", references: [product]) {
    ApiOperation.get(
        name: "get",
        path: .relative("/products/{product_id}"),
        security: .unsecured,
        parameters: [.path("product_id", .string(), propertyName: "productId")],
        response: product.asRef
    )
}

let package = ApiPackage(
    name: "Example",
    targetDirUrl: URL(fileURLWithPath: "../Api/Sources/Api/Generated"),
    modules: [
        ApiModule(name: "Catalog", definitions: [products])
    ]
)

try ApiPackageGenerator(package: package).write(outputPolicy: .replaceManagedFiles)
```

`references` declares the model, and `asRef` uses it. The path is relative to the directory where you run the program. With `.replaceManagedFiles`, the generator only replaces and removes files that it wrote. [Where generated files go](/docs/roundtrip-generator/documentation/generated-files/) explains the other policies.

## Generate the client

Run it from the `api-generator` directory:

```sh
swift run ApiGenerator
```

The first build takes a while, because the generator uses SwiftSyntax. The client is now in `Example/Api/Sources/Api/Generated`.

## Add a manifest for the client

The Swift client is source code without a manifest, so that you can put it in any target. Here it gets a package of its own. Its code uses the two products of [RoundTrip](/docs/roundtrip-swift/):

```swift title="Package.swift"
// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "Api",
    platforms: [
        .iOS(.v18),
        .macOS(.v15)
    ],
    products: [
        .library(name: "Api", targets: ["Api"])
    ],
    dependencies: [
        .package(url: "https://github.com/modern-swift-dev/roundtrip-swift.git", from: "4.0.0")
    ],
    targets: [
        .target(
            name: "Api",
            dependencies: [
                .product(name: "RoundTrip", package: "roundtrip-swift"),
                .product(name: "RoundTripREST", package: "roundtrip-swift")
            ]
        )
    ]
)
```

Save it as `Example/Api/Package.swift`, and check that the client compiles:

```sh
swift build --package-path ../Api
```

<!-- separate example -->

## Call the operation

Add the `Api` package to your app. A client needs a base URL, and it asks your code for an API key and default headers:

```swift
import Api
import Foundation
import RoundTrip
import RoundTripREST

struct Server: BaseURLProvider {
    let baseURL = URL(string: "https://api.example.com")
}

struct Credentials: ApiKeyProvider {
    let apiKey: String? = nil
}

struct Headers: DefaultHttpHeaderProvider {
    func provideDefaultHeaders() -> [String: String] {
        ["Accept-Language": "en"]
    }
}

let api = ApiModules(
    apiKeyProvider: Credentials(),
    baseURLProvider: Server(),
    networkService: NetworkService(),
    httpHeaderProvider: Headers()
)
```

`ApiModules` has a property for each module, with the services of the module. The names come from the contract:

```swift
let result = try await api.catalogModule.productsAsyncApi.get(request: .init(productId: "p1"))
print(result.value.title)
```

The call throws an `ApiError` when the server answers with a status that the contract does not accept.

## Next steps

- [The parts of a contract](/docs/roundtrip-generator/documentation/contracts/)
- [Generate a Swift client](/docs/roundtrip-generator/documentation/swift-client/): uploads, event streams, and message channels.
- [Generate several targets from one contract](/docs/roundtrip-generator/documentation/multiple-targets/)
