---
title: "Serve several API majors"
description: "Change an operation incompatibly while older apps keep working."
group: Guides
order: 20
---

# Serve several API majors

A breaking change starts the next API major, served under its own path prefix such as `/api/v2` while the previous major keeps being served under `/api/v1`. Declare the majors an operation belongs to with `versioned(_:)`. An operation without majors is unversioned: every major serves it at its declared path, for example a `GET /api/meta` endpoint reporting which majors the server supports.

```swift
import GeneratorModels

let category = ApiTypeSchema.object("ProductCategory") { .string("name") }
let productV1 = ApiTypeSchema.object("Product") { .string("title") }
let productV2 = ApiTypeSchema.object("Product") {
    ApiModelProperty.string("title")
    ApiModelProperty.ref("category", of: category)
}
let productId = ApiParameter.path("product_id", .int64())

let catalog = ApiModule(name: "Catalog", definitions: [
    ApiService(name: "Products", operations: [
        // Unchanged between majors: one declaration, one set of types.
        .get(name: "listCategories", path: .relative("/categories"), response: .array(category.asRef))
            .versioned(.v1, .v2),
        // Changed incompatibly in v2: one operation per major, each with its own types.
        .get(name: "get", path: .relative("/products/{product_id}"), parameters: [productId], response: productV1.asRef)
            .versioned(.v1),
        .get(name: "get", path: .relative("/products/{product_id}"), parameters: [productId], response: productV2.asRef)
            .versioned(.v2)
    ], references: [productV1, productV2])
], references: [category])
```

Use `ApiMajor(3)` for majors after the predefined `.v1`, `.v2`, and `.v3`.

The two types can both be called `Product`, because the code of each major keeps them apart. The product of v1 is `v1catalog.products.models.Product` in Spring Boot, `V1CatalogProductsProduct` in Vapor, and `V1CatalogProduct` in Express.

## Generate a client for one major

`package.major(.v1)` returns the contract of one major. Its operations move under `/api/v1`, and unversioned ones keep their path. Operations and types that only other majors use are gone.

Generate each client and each OpenAPI document from such a contract. Their generators refuse a contract whose majors are not resolved.

## Generate a server for all majors

Give the server generators the contract as it is. The Vapor, Express, and Spring Boot generators call `package.allMajors()` themselves, so one server serves every major. The operations of each major move into a copy of their module that is named after the major, such as `V1Catalog` and `V2Catalog`.

- A type that several majors use moves to the references of the package, so that its name, such as `ProductCategory`, does not depend on a major. If another type there has that name, it stays in its module or service, such as `CatalogProductCategory` in Vapor.
- Types of the package that share a name move into a module of the one major that uses each, such as `V1` and `V2`. If there are copies of a module without a name, which have these names, they move into those.

## Change the path prefix

Both functions have a `pathPrefix`, which is `/api` by default and goes before the segment of the major. Slashes around it make no difference: `/api/` is the same as `/api`, and `/` means no prefix. Absolute and runtime paths get no prefix.

The server generators use the default. For another prefix, pass them `package.allMajors(pathPrefix:)`. They do not change a contract that is already resolved.

<!-- separate example -->

## Use two majors in one app

An app has one client for each major that the server still serves. Generate each into its own place, and let the client of the older major use the runtime of the newer one:

```swift
import Foundation
import GeneratorModels
import KotlinApiGenerator
import TypeScriptApiGenerator

let status = ApiService(name: "Status", operations: [
    .get(name: "get", path: .relative("/status")).versioned(.v1, .v2)
])
let root = URL(fileURLWithPath: "generated")
let basePackage = ApiPackage(name: "Example", targetDirUrl: root, modules: [ApiModule(name: "Meta", definitions: [status])])

let v2 = basePackage.major(.v2), v1 = basePackage.major(.v1)
let shared = root.appendingPathComponent("app/shared")
try KotlinApiPackageGenerator(package: v2.output(to: shared), options: .existingProject(basePackage: "com.example.api")).write()
try KotlinApiPackageGenerator(
    package: v1.output(to: shared),
    options: .existingProject(basePackage: "com.example.apiv1", runtimePackage: "com.example.api", objCNamePrefix: "V1")
).write()

let web = root.appendingPathComponent("web")
try TypeScriptApiPackageGenerator(package: v2.output(to: web), options: .existingProject(sourceDirectory: "src/api")).write()
try TypeScriptApiPackageGenerator(
    package: v1.output(to: web),
    options: .existingProject(sourceDirectory: "src/api/v1", runtimeModule: "../runtime.js")
).write()
```

### Where the second client goes

- **Swift:** one target for each major. An app imports both and tells them apart by module, such as `ApiV1.CatalogProductsApi` and `Api.CatalogProductsApi`. Both use the runtime of the RoundTrip library.
- **Kotlin Multiplatform and Android:** one base package for each major. The clients can share a source root as long as neither base package contains the other, because a generator only removes old files inside its own base package. `runtimePackage` names the client whose runtime this one uses. In a Kotlin Multiplatform client, `objCNamePrefix` goes in front of the names of its types in Swift, such as `V1CatalogProductsProduct`, so that one iOS framework can export both majors. See [Names that Swift sees](/docs/roundtrip-generator/documentation/kotlin-multiplatform-client/#names-that-swift-sees).
- **TypeScript:** one source directory for each major. It can be inside the one of another client, such as `src/api/v1` in `src/api`, because a generator never removes files from subdirectories. `runtimeModule` is the path from the source directory to the `runtime.js` of the other client. A v1 client inside the source directory of a standalone package is compiled with it.

### Share one connection

With a shared runtime, one client object serves every major. This is the `RestClient` of Swift and Android, the `KtorRestClient` of Kotlin Multiplatform, and the `ApiClient` of TypeScript. In Kotlin, each operation passes its own serializer in `ApiResponseType`, so two types called `Product` are both decoded correctly.

The [sample projects](/docs/roundtrip-generator/documentation/repository-samples/) serve two majors from every server, and use both side by side in the clients.
