---
title: "Generate several targets from one contract"
description: "Write clients, servers, and an OpenAPI document from the same package, each to its own directory."
group: Guides
order: 3
---

# Generate several targets from one contract

Build one `ApiPackage`. For each target, call `output(to:)` to get the same contract with another output directory. The copies keep their models, so every target describes the same types.

```swift
import Foundation
import GeneratorModels
import OpenApiYamlGenerator
import SwiftApiGenerator
import TypeScriptApiGenerator

let user = ApiTypeSchema.object("User") { .string("name") }
let users = ApiService(name: "Users", references: [user]) {
    .get(name: "list", path: .relative("/users"), response: .array(user.asRef))
}

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)

let basePackage = ApiPackage(
    name: "Example",
    targetDirUrl: root.appendingPathComponent("generated/swift"),
    modules: [
        ApiModule(name: "Admin", definitions: [users])
    ]
)

try ApiPackageGenerator(package: basePackage).write()
```

Add the product of each generator to your manifest, and pass its options to it:

```swift
let typeScriptPackage = basePackage.output(
    to: root.appendingPathComponent("generated/typescript")
)

try TypeScriptApiPackageGenerator(
    package: typeScriptPackage,
    options: TypeScriptGeneratorOptions(
        packageName: "example-api",
        packageVersion: "1.0.0",
        flavor: .tanStackQuery
    )
).write()

let openApiPackage = basePackage.output(
    to: root.appendingPathComponent("generated/openapi")
)

try OpenApiYamlPackageGenerator(
    package: openApiPackage,
    options: OpenApiYamlGeneratorOptions(
        title: "Example API",
        version: "1.0.0",
        servers: ["https://api.example.com"]
    )
).write()
```

Each target has its own options. The guide of each target shows them:

- Clients: [Swift](/docs/roundtrip-generator/documentation/swift-client/), [Kotlin Multiplatform](/docs/roundtrip-generator/documentation/kotlin-multiplatform-client/), [Android](/docs/roundtrip-generator/documentation/android-client/), and [TypeScript](/docs/roundtrip-generator/documentation/typescript-client/)
- Servers: [Vapor](/docs/roundtrip-generator/documentation/vapor-server/), [Express](/docs/roundtrip-generator/documentation/express-server/), and [Spring Boot](/docs/roundtrip-generator/documentation/spring-boot-server/)
- Documentation: [OpenAPI](/docs/roundtrip-generator/documentation/openapi-document/)

If an operation is only for some of them, see [Hide operations from clients or documentation](/docs/roundtrip-generator/documentation/internal-operations/). To serve two versions of an API, see [Serve several API majors](/docs/roundtrip-generator/documentation/api-majors/).
