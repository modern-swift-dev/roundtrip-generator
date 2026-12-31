# Code Generator Tutorial

This tutorial explains how to describe one REST API model in Swift and generate client, server, and documentation artifacts for existing projects.

## What It Generates

- `SwiftApiGenerator`: Swift REST client source files.
- `SwiftVaporGenerator`: Vapor server project scaffolding, controllers, request models, service protocols, runtime files, and optional `Package.swift`, run target, and Dockerfile.
- `KotlinApiGenerator`: Kotlin Multiplatform client project with generated runtime, Koin module, optional mocks, Gradle files, models, operations, and API services.
- `KotlinAndroidApiGenerator`: Android library using Retrofit, OkHttp, kotlinx.serialization, suspend services, and optional Koin bindings and mocks.
- `KotlinSpringBootGenerator`: Kotlin Spring Boot server project with controllers, service interfaces, request models, runtime files, application entry point, and Gradle files.
- `TypeScriptApiGenerator`: TypeScript client package, with optional TanStack Query helpers.
- `TypeScriptBackendGenerator`: Express 5 and Zod 4 TypeScript backend routes.
- `OpenApiYamlGenerator`: OpenAPI YAML file for documentation, contract review, and external tooling.
- `GeneratorModels`: public API description model types shared by every generator.
- `GeneratorBuilder`: small string/node builder primitives used internally by generators.

## Recommended Integration Shape

Use a dedicated generator executable instead of describing APIs inside application targets directly.

```text
YourRepo/
  api-generator/        Swift executable package, depends on roundtrip-generator
  ios-app/
  web-app/
  backend/
  generated/
```

That executable imports `GeneratorModels` plus the generator targets you need, builds one `ApiPackage`, and writes output into controlled generated directories. Commit the API description source. Commit generated output only if that matches your project workflow.

Generated output policy differs by generator:

- Swift client `ApiPackageGenerator.write()` replaces the contents of `targetDirUrl` by default, and restores them if that fails. Use `write(outputPolicy: .replaceManagedFiles)` to preserve handwritten files, or `.neverOverwriteExisting` to reject collisions. Keep whole-directory replacement confined to generated-only directories.
- Kotlin, TypeScript, Spring Boot, and Vapor generators use managed-file overwrite policies. Their default is to replace generated/managed files and avoid silently taking ownership of normal user files.
- Every generated file has a marker, and the marker names the generator that wrote it. A generator never replaces or deletes a file that another generator wrote: it throws a `GeneratedFileOwnershipError` that names that generator. Give each generator its own output directory, or its own source directory or base package inside a shared project.
- The output directory can be new or existing, and can be reached through a symbolic link. A link inside it cannot lead generated files out of it.
- Generators that write one file per type or operation refuse names whose files differ only in case, such as `UserId` and `UserID`, on every platform. On macOS and Windows both would be the same file. Renaming `UserId` to `UserID` replaces the old file.
- Swift client generation writes source files only. You own the consuming `Package.swift` and any external dependencies.
- Vapor, Kotlin, Spring Boot, TypeScript, and OpenAPI generators can write broader project files depending on their options.

## Add the Generator to a Swift Executable

Add this repository as a dependency of your generator executable:

```swift
// api-generator/Package.swift
// swift-tools-version:6.4
import PackageDescription

let package = Package(
    name: "api-generator",
    platforms: [
        .macOS(.v15)
    ],
    dependencies: [
        .package(url: "https://github.com/modern-swift-dev/roundtrip-generator.git", .upToNextMinor(from: "0.9.0"))
    ],
    targets: [
        .executableTarget(
            name: "ApiGenerator",
            dependencies: [
                .product(name: "GeneratorModels", package: "roundtrip-generator"),
                .product(name: "SwiftApiGenerator", package: "roundtrip-generator"),
                .product(name: "TypeScriptApiGenerator", package: "roundtrip-generator"),
                .product(name: "OpenApiYamlGenerator", package: "roundtrip-generator")
            ]
        )
    ],
    swiftLanguageModes: [.v6]
)
```

To work against a local checkout, use `.package(path: "../roundtrip-generator")` instead.

## First API Definition

Create a small executable that describes one resource and generates a Swift client.

```swift
import Foundation
import GeneratorModels
import SwiftApiGenerator

let output = URL(fileURLWithPath: "../ios-app/GeneratedApi/Sources/Api")

let user = ApiTypeSchema.object("User") {
    ApiModelProperty.string("name")
    ApiModelProperty.string("email").optional
}

let createUser = ApiTypeSchema.object(
    typeName: "CreateUserRequest",
    properties: [
        .string("name"),
        .string("email")
    ]
)

let usersDefinition = ApiService(
    name: "Users",
    operations: [
        .get(
            name: "get",
            path: .relative("/users/{user_id}"),
            security: .secured,
            parameters: [
                .path("user_id", .int64(), propertyName: "userId")
            ],
            response: user.asRef
        ),
        .post(
            name: "create",
            path: .relative("/users"),
            security: .secured,
            request: createUser.asRef,
            response: user.asRef,
            acceptableStatuses: [200, 201]
        )
    ],
    references: [
        user,
        createUser
    ]
)

let package = ApiPackage(
    name: "Example",
    targetDirUrl: output,
    modules: [
        ApiModule(name: "Admin", definitions: [usersDefinition])
    ]
)

try ApiPackageGenerator(package: package).write()
```

Run the executable:

```sh
swift run --package-path api-generator ApiGenerator
```

## Model Concepts

`ApiPackage` is the top-level contract. It contains modules, shared types, imported modules, output location, and generation flags. Reference and import collections default to empty. The Swift client generator supplies `Foundation`, `RoundTrip`, and `RoundTripREST` imports; use `imports` for additional dependencies.

`ApiModule` groups definitions and module-level shared models. Module names are used in directory structure and generated type names.

`ApiService` groups operations for one API surface, usually close to one backend service or controller. Definition names are used in generated file names and type names.

`ApiOperation` describes one endpoint: name, method, path, security, parameters, request type, response type, acceptable statuses, and extra imports. Convenience constructors exist for common verbs, including `get`, `post`, `postMultipart`, `patch`, `put`, and `delete`. They accept status 200 unless you pass `acceptableStatuses`; `post` and `postMultipart` also accept 201 and 204, and `delete` 204 and 205. With a typed response, these defaults leave out 204 and 205, which have no body. The Kotlin and TypeScript clients refuse a typed response with such a status when you list it yourself.

`ApiTypeSchema` describes generated or referenced payload types. Common shapes include objects, arrays, enums, dictionaries, binary/file payloads, dynamic objects, references, and generic references.

### Integers

An `.int` has 64 bits in every target: `Int` in Swift, `Long` in Kotlin, and `format: int64` in the OpenAPI document. So do the values of integer enums. A `.uint` also has 64 bits: `UInt` in Swift, `ULong` in Kotlin, and `format: uint64`. Use `.int32` or `.uint32` for an integer that must fit in 32 bits.

The TypeScript client holds every integer as a `number`, which is exact between -9007199254740991 and 9007199254740991. It refuses a parameter default outside that range, because it would send another value.

### Dates and UUIDs on the wire

Every target writes and reads the same forms in JSON, whether in bodies, stream events or channel messages:

- An instant (`.date` in `ApiTypeSchema`) is written in ISO 8601 in UTC and keeps at least its milliseconds, such as `2026-12-24T10:20:40.123Z`. Every target reads instants with and without a fraction. A target may leave out a fraction that is zero, so compare instants, not their text.
- A UUID is written in lower case, such as `3f2a9c1e-5b7d-4e8f-a6c0-9d1b2e3f4a5b`, as RFC 9562 asks, and read in any case. The Swift client and Vapor models hold a `UUID`; every other target holds the string it received and passes it on unchanged.

Parameters use the same forms. A `.dateTime` parameter is an instant, and a `.date` parameter is a day such as `2026-12-24`, in paths, queries, headers and cookies. The Swift client and Vapor hold a day as a `Date`, midnight in UTC: a `Date` made for midnight in another time zone may name the day before, so build it from a calendar set to `.gmt`.

UUIDs have no parameter type: they travel as strings in paths, queries, headers and cookies, exactly as your code passes them. In Swift, pass `id.uuidString.lowercased()`, because `uuidString` is in upper case.

The Swift client and Vapor write milliseconds in place of the `.iso8601` date strategy of `JSONEncoder`, which drops them. `.iso8601` is the default of both `RestClient` and Vapor. A client or server whose encoder has any other date strategy keeps it, so set one, such as `.formatted` or `.custom`, if a peer cannot read fractions.

### Parameter values on the wire

Every generated server reads the text of a path, query, header or cookie parameter by the same rules, and every generated client writes text that follows them:

- **Arrays** are one value with a comma between the items: `?ids=1,2,3`. Spaces and tabs around an item are removed and empty items are ignored, so `X-Ids: 1, 2,,3` is `[1, 2, 3]`. A repeated query parameter or header is one array: `?ids=1&ids=2,3` is also `[1, 2, 3]`.
- **An empty array** is an empty value, `?ids=`. It is not a missing parameter: the service receives an empty array even if the parameter has a default. Clients send an empty array when you pass one, and leave the parameter out when you pass `nil`, `null` or `undefined`. In a path, clients refuse an empty array, because it would call another endpoint.
- **An empty string** stays an empty string. An empty value of any other type, such as `?limit=`, counts as missing: an optional parameter is absent or gets its default, and a required one is answered with `400`.
- **Numbers** are decimal digits with an optional sign, **booleans** are `true` or `false`. Anything else is answered with `400`, and so is a number or boolean that is repeated.
- **Names** are matched exactly, also when they contain brackets: `filter[name]` is an ordinary name.

Generated clients percent-encode every character that a URL reserves. Other clients should too, because servers disagree on the characters `"<>[\]^{|}`, the backquote, non-ASCII characters and a `%` without two hexadecimal digits behind it. JavaScript's `URL`, for example, leaves the brackets of `?filter[name]=a b` as they are.

- **Spring Boot** on Tomcat answers `400` to all of them, except brackets in a query, which the generated application [allows](#brackets-in-spring-boot-queries).
- **Express** takes them as text: `?text=100%` is `100%`.
- **Vapor** does the same, with one exception. When the server runs on macOS, Foundation loses the difference between `%20` and `%2520` in a query or path that contains one of them, so a request that may have either gets a `400`. On Linux, both are read correctly.

A string item of an array cannot contain a comma, be empty, or start or end with a space, because servers could not tell it from two items, none, or a shorter one. Send such strings in a request body.

**Header values must be printable ASCII.** Browsers, HTTP libraries and servers disagree on the encoding of other characters, so generated clients refuse them before sending anything: `InvalidHeaderValueError` in Swift, `ApiError.InvalidHeaderValue` in Kotlin, and an `ApiError` in TypeScript, each naming the header. This includes the event ID a client resumes a stream from, which travels in `Last-Event-ID`: servers must use ASCII event IDs. The Swift client does not check the default headers of its `DefaultHttpHeaderProvider`. Encode other text, for example with percent-encoding or Base64, or send it in the query or the body.

**A header of a request replaces a default header of the same name**, whatever the case of either, in the TypeScript and Kotlin clients. This applies to operations, event streams and message channels. A default `Content-Type` never replaces the one of a body.

### Unknown enum values and fields

Clients and servers meet peers that are older and newer than themselves, so adding an enum value or an object field must not break either side.

String enums tolerate unknown values by default (`supportGarbage: true`). Decoding a value the enum does not declare yields an extra `garbage` case (`Garbage` in Kotlin, `"__garbage__"` in TypeScript) instead of failing. This applies to the Swift client, the Kotlin Multiplatform and Android clients, the TypeScript client, and the Vapor and Spring Boot servers. Spring Boot passes an unknown value in a request body, path, query, or header to the service as `Garbage` instead of answering 400. OpenAPI marks these enums with `x-supports-unknown-values: true`. The Express backend validates enums strictly and does not apply this fallback; [ADR-0001](https://github.com/modern-swift-dev/roundtrip-generator/blob/main/docs/adr/0001-typescript-backend-generation-boundary.md#exception-unknown-enum-values) records this exception.

Turn it off for an enum whose unknown values must be rejected:

```swift
let uploadState = ApiTypeSchema.stringEnum(typeName: "UploadState", values: [(name: "queued", rawName: "queued")], supportGarbage: false)
let state = ApiModelProperty.stringEnum("state", values: ["queued", "stored"], supportGarbage: false)
```

The `garbage` case is reserved: an enum that tolerates unknown values cannot declare a case named `garbage`, in any spelling that generates that name, such as `Garbage`, or a raw value `__garbage__`. Every generator refuses it. The case exists for decoding; do not send it.

Dynamic objects tolerate unknown variants the same way, also by default: a discriminator value no variant declares decodes to an extra `garbage` variant that keeps the full JSON and encodes back unchanged, in every target that tolerates unknown enum values. The variant is `garbage(GeneratedJSONValue)` in the Swift client and Vapor, `Garbage(raw)` in Kotlin and `{ objectType: "__garbage__"; rawValue }` in TypeScript. Only an unknown discriminator is garbage: a declared variant with an invalid or missing payload or extra property, a missing discriminator or one that is not a string, and JSON that is not an object are decoding errors in the clients and a `400` from Vapor and Spring Boot. As in any Kotlin model, a missing extra property that has an initial value gets that value in the Kotlin targets. OpenAPI marks them with `x-supports-unknown-values: true`, and the Express backend rejects them. Pass `supportGarbage: false` to `ApiTypeSchema.dynamicObject(...)` to make an unknown variant a decoding error; a dynamic object that tolerates unknown variants cannot declare a variant named `garbage` or a raw value `__garbage__`.

Unknown object fields are ignored by generated Swift `Codable` models, the Android and Kotlin Multiplatform runtimes' `JsonBodyCodec`, the TypeScript client's decoders, and the Spring Boot server's JSON configuration. Kotlin Multiplatform models carry `@JsonIgnoreUnknownKeys`, so they ignore unknown fields whatever `Json` the application's `BodyCodec` decodes with. The annotation needs kotlinx.serialization 1.8 or later; versions before 1.13 may report it as experimental (1.11 does) with a compiler warning.

`ApiParameter` describes path, query, header, and cookie parameters. Parameters can be optional or immutable, can use custom property names, and can hold defaults depending on the data type. In the Swift client, an immutable parameter is set once, when the request is created. With a default it is a constant that is always sent and cannot be set.

`ApiAuthorizationHeaderPolicy` controls whether the generator injects authorization-related parameters. Secured operations include the predefined `Authorization` header parameter.

## Typed Collection Builders

Array initializers and typed builder closures are interchangeable. Builders accept single values, reusable arrays, `if`/`else`, and `for` loops while preserving declaration order:

```swift
let auditProperties: [ApiModelProperty] = [.date("created_at")]
let includeAudit = true

let project = ApiTypeSchema.object("Project") {
    .string("name")
    if includeAudit {
        auditProperties
    }
}

let projects = ApiService(name: "Projects", references: [project]) {
    .get(name: "list", path: .relative("/projects"), response: .array(project.asRef))
}

let module = ApiModule(name: "Admin") {
    projects
}

let package = ApiPackage(name: "Example", targetDirUrl: output) {
    module
}
```

`ApiRestResourceGroup` also accepts a resource builder closure. Each closure accepts only its schema element type; a property cannot accidentally appear in an operations block. Use explicit names such as `ApiModelProperty.string(...)` for consecutive declarations: Swift parses consecutive leading-dot expressions as one chained expression. Array initializers retain their usual `.string(...)` shorthand.

## Model Ownership and References

Declare a model once and reuse that value when registering it and creating `.asRef`:

```swift
let user = ApiTypeSchema.object("User") { .string("name") }
let users = ApiService(name: "Users", references: [user]) {
    .get(name: "get", path: .relative("/users"), response: user.asRef)
}
```

Choose the owner based on where the model is used:

| Declaration | Ownership |
| --- | --- |
| `ApiService(references:)` | Generated for that service definition |
| `ApiModule(references:)` | Generated once for that module |
| `ApiPackage(references:)` | Generated at the package root |
| `ApiPackage(commonReferences:)` | Supplied by another package; not generated here |
| `ApiPackage(referencedModules:)` | Modules supplied by parent packages |

`.asRef` references a declaration; it does not register it. Separately constructing another object named `User` creates another model identity. Every generator refuses a reference to a model that is in none of these lists, unless a [type mapping](#customize-type-mappings) replaces it. The error names the missing model and the model and property, or the operation, that uses it, with guidance when a same-named declaration has a different identity.

`.reference(typeName: "User")` refers to a model by its name alone. That needs exactly one model with the name in the whole contract, inline ones included, whatever module or service uses it. Every generator refuses a name that several models have. Prefer `.asRef`, which always stands for its own model.

#### Recursive models

A model that refers to itself cannot use its own `.asRef`. Give it an identifier, and refer to that:

```swift
let categoryID = UUID()
let category = ApiTypeSchema.object(typeName: "Category", properties: [
    .string("name"),
    .array("children", of: .reference(typeName: "Category", uuid: categoryID))
], uuid: categoryID)
```

Two models that refer to each other work the same way: one of them refers to the identifier of the other. A reference with an identifier always stands for the model with that identifier, even when another model has the same name.

A Swift struct or enum cannot contain a value of its own type, so the Swift client and Vapor refuse a model that leads back to itself without an array or a map in between, such as a `Page` with an optional `parent` page. The error lists the properties of the cycle. Put one of them in an array or a map, or make one of the models a class with `isValueType: false`. The other targets generate such models.

#### Type names in Swift and Vapor

Models keep the names of the contract, also when Swift, Foundation, RoundTrip or Vapor has a type of the same name, such as `Task`, `Error`, `Data`, `Date` or `Request`. The generated code then writes the other type with its module, such as `Foundation.Date`. In your own code, do the same: a file that uses such a model and the other type needs `Foundation.Date` or `Vapor.Request`.

A package, a module and a service can each have a type of the same name, and an operation uses the one it refers to. Types of a module or service are written with their path, such as `ShopItemsApi.Address`. A package-level type that another one hides also gets a type alias with the prefix `Package`: `PackageAddress` is the package's `Address`.

Generation fails with an error that names the type in the few cases that cannot work:

- Two declarations get the same name. Examples are an inline request body named `Request` in the Swift client, which nests a `Request` in every operation; a package-level type named like one of the generated runtime, such as `PagedResults` in Vapor; and a module `ShopItems` next to a service `Items` of the module `Shop`.
- A package-level type hides a type that has no name with a module on every platform, such as `URLRequest`, which is in another module on Linux.

#### Equality and class models in Swift and Vapor

A model is `Equatable` or `Hashable` when it has that protocol (`protocols: ["Hashable"]`) or a property with the flag `equatable` or `hashable`:

- With flagged properties, only those count. A property flagged `hashable` also counts for equality. If no property is flagged `hashable`, a `Hashable` model is hashed by the ones flagged `equatable`.
- Without flagged properties, every property of the model counts.
- A class model (`isValueType: false`) without flagged properties is equal to itself only.

The type of each property that counts must have the same protocol, or generation fails with an error that names the property. A dynamic object has both protocols when all its payloads and extra properties do.

A class model is not `Sendable`. It can be a request body in both targets, and a JSON response in Vapor. The Swift client refuses it in responses, and both refuse it in events and channel messages. If your code shares its instances safely, give it the protocol `@unchecked Sendable`, and it works everywhere. The plain protocol `Sendable` is refused, because the properties of the class can change.

For externally supplied types without a schema declaration, use `.reference(typeName: "ExternalUser", strict: false)` and provide the target's imports/type mapping. Without `strict: false`, a reference stands for a model of the contract. Keep scope explicit to control generated names and ownership.

## Customize Type Mappings

Kotlin, Android, Spring Boot, and TypeScript options provide `.mapping(...)`. It preserves unrelated defaults and replaces an existing mapping with the same API type name:

```swift
let options = TypeScriptGeneratorOptions()
    .mapping(.init(
        apiTypeName: "ExternalUser",
        typeScriptType: "ExternalUser",
        imports: ["import type { ExternalUser } from \"domain-models\";"]
    ))
```

Passing `typeMappings:` to the initializer still replaces the entire mapping list. Use the fluent helper for normal additions and overrides.

In the TypeScript client, a mapped type can be used everywhere: as a request, a response, a parameter, a stream event, a channel message, or inside a model or a list. The client generates no model for it, even when the contract declares one, and passes its values on as they are in the JSON: what you receive is the parsed JSON, and what you send is written with `JSON.stringify`, including the `toJSON()` of a class. Each generated file gets the `imports` of the mapped types it uses, so write their paths relative to `sourceDirectory`. The type can be any TypeScript type, such as `string | number`.

The default mappings are for the runtime's `DateInterval`, `LocalizedData`, `PagedResults` and `PatchableValue`. A model that your contract declares with one of these names is used instead. A contract that uses both a model named `PagedResults` and paged results is refused.

## Preview Generated Output

All eight generators expose `generatedFiles()` so you can inspect relative paths and contents before writing:

```swift
let generator = ApiPackageGenerator(package: package)
for file in try generator.generatedFiles() {
    print(file.relativePath)
}
try generator.write(outputPolicy: .replaceManagedFiles)
```

Preview does not create or modify the destination. Swift writing validates automatically; a separate `ApiPackageValidator` call is only needed for an explicit Swift validation step. Swift managed writes reject collisions with handwritten files, remove stale marked generated Swift sources, and leave the previous output as it was if they fail.

## Manual Operations

Use manual operations when endpoint shape does not match a conventional REST resource.

```swift
let receipt = ApiTypeSchema.object(
    typeName: "UploadReceipt",
    properties: [
        .string("id"),
        .string("state")
    ]
)

let upload = ApiOperation.postMultipart(
    name: "uploadMultipart",
    path: .relative("/uploads/multipart"),
    security: .secured,
    parameters: [
        .query("compress", .bool(false)).optional,
        .header("X-Trace-Id", .string(), propertyName: "traceId").optional
    ],
    multiParts: [
        "file",
        "metadata"
    ],
    response: receipt.asRef,
    acceptableStatuses: [200, 201]
)
```

Multipart parts are required, single and binary unless declared otherwise:

```swift
upload
    .withOptionalMultipartParts(["metadata"])
    .withTextMultipartParts(["metadata"])
    .withRepeatedMultipartParts(["file"])
    .withMaxMultipartParts(["file": 5])
```

Clients refuse to send a request without its required parts, except the TypeScript client, and append a repeated part once per value: `appendBodyPart…` in Swift, `additionalParts` in Kotlin, and an array in TypeScript. The Kotlin clients throw `ApiError.MissingRequiredPart`, which names the missing part, and send a part's content type only when you give one. Vapor and Spring Boot read a repeated part as a list, in the order it was sent, and answer `400` to more parts than the maximum. They leave an absent part `nil` or empty, for the service to judge. The TypeScript backend always gives lists, and rejects missing required parts and more parts than the maximum. `withTextMultipartParts` only affects the OpenAPI document: every server reads a part with or without a filename. Every generator refuses options for a part that the operation does not declare, and a maximum below 1.

A `GET` cannot have a request body: OkHttp, `URLSession` and `fetch` all refuse to send it, so every generator refuses such an operation. Use another method, or query parameters.

A `.file` request can have any media type. Clients send the type of the file, or `application/octet-stream` when they do not know it: a `Blob` or `File` has a type, `ApiFileContent` in Kotlin Multiplatform has a `contentType`, and the Swift and Android clients do not look for one. Every server accepts any type, and a request without one, except that Spring Boot answers `415` to files of type `application/x-www-form-urlencoded` or `multipart/*`, because Spring parses forms before a controller can read their bytes. The OpenAPI document declares `*/*`.

The media type of a `.binary(mimeType:)` body can be a wildcard, such as `image/*`:

- **Request.** Clients get a required `contentType` property for the concrete type of each request, such as `image/png`. Vapor, Spring Boot and the TypeScript backend accept every type the wildcard covers, and answer an error to any other.
- **Response.** The service chooses the type: it sets a concrete `Content-Type`, such as `image/png`, in the headers of the response it returns. Vapor and Spring Boot answer `500` when it is missing or not covered by the wildcard.

Vapor and Spring Boot pass an empty binary or file body to the service as empty data.

Useful path forms:

- `.relative("/users/{user_id}")`: relative API path with generated path substitution.
- `.absolute(...)`: absolute path when the generated request should keep a full URL.
- `.runtime`: path supplied by runtime/request values.

Path parameters are percent-encoded. Generated clients refuse an empty value, `.` and `..` with their own error (`ApiError.invalidURL` in Swift, `ApiError.InvalidUrl` in Kotlin and `ApiError.invalidUrl()` in TypeScript) before sending anything, because a URL resolves these values, encoded or not, to another endpoint.

Two operations cannot have the same method and relative path. The names of placeholders make no difference, so `GET /items/{id}` and `GET /items/{name}` are the same route, and every generator refuses them. Neither does a slash at the end: `/items` and `/items/` are one route too. Operations that differ in method, or in the rest of the path, can name the same placeholder differently, such as `GET /users/{id}` and `GET /users/{user_id}/posts`. A message channel can share its path with an ordinary `GET` in Express and Spring Boot; the Vapor and OpenAPI generators refuse that.

#### Text in relative paths

Any character in a relative path stands for itself, whether you write it plainly or percent-encoded: `/café` and `/caf%C3%A9` are the same path, and `/items:batch`, `/fn(x)` and `/100%` need no escaping. Clients, servers and OpenAPI documents all use one encoding, in which the characters that URLs allow in a path stay as they are, except for `;`, which is sent as `%3B`. Text is case-sensitive.

`{name}` is a placeholder; write `%7B` and `%7D` for braces, and `%2F` for a slash inside a segment. A placeholder can have text around it, such as `/files/{name}.json`, `/items/{id}:cancel` or `/ranges/{low}..{high}`, where the last placeholder gets the text after the last `..`. The Vapor generator refuses these paths, because Vapor only matches whole segments.

Every generator refuses a relative path that not every target could send or match:

- `?` or `#`: declare a query parameter instead. `%3F` and `%23` are fine, and absolute and runtime URLs may have a query and a fragment.
- Two placeholders without text between them, such as `{a}{b}`.
- An empty segment, `.` or `..`, such as in `/items//parts`.
- Control characters, and percent-encoded bytes that are not UTF-8.

#### Statuses with their own response

An operation has one response, which every acceptable status returns. Two settings describe the statuses that differ:

```swift
ApiOperation.get(
    name: "read",
    path: .relative("/reports/{id}"),
    security: .unsecured,
    parameters: [.path("id", .string())],
    response: report.asRef,
    acceptableStatuses: [200, 202],
    publicErrors: [.init(status: 409, response: .json(conflict.asRef))]
)
.withSuccessResponse(status: 202, response: .json(progress.asRef), requiredHeaders: ["Retry-After"])
```

`withSuccessResponse` gives an acceptable status its own body and the response headers it must have. `publicErrors` declares error statuses and their bodies. Only two targets use these settings:

| Target | `withSuccessResponse` | `publicErrors` |
| --- | --- | --- |
| Express | The handler returns the status with `generatedResponse(value, { status, headers })`. The server checks and encodes that status's body, and fails when a required header is missing. | The handler returns the error in the same way, or [`mapError`](#typescript-backend-middleware-and-thrown-errors) maps a thrown error to it. |
| OpenAPI | Documents the body and the headers of the status. | Documents the status and its body. |
| Vapor and Spring Boot | Ignored: a service returns the operation's response with every acceptable status. | Ignored: a service cannot return a status that is not acceptable, and the application turns thrown errors into responses. |
| Swift, Kotlin Multiplatform, Android and TypeScript clients | Ignored: every acceptable status is read as the operation's response, so a status with another body makes the call fail or return the wrong value. | Ignored: the call fails as for any other status that is not acceptable, and the error has the raw response. |

In Express, one `output` [schema binding](#typescript-backend-integration) receives the values of all successful statuses with a JSON body, so it must accept each of them, for example with `z.union`.

Every generator refuses statuses that contradict each other:

- a status outside 100 to 599, or a public error outside 400 to 599
- the same status twice among the acceptable and client-only statuses, or among the public errors
- a status that is both acceptable and a public error
- `withSuccessResponse` for a status that is not in `acceptableStatuses`, or twice for the same status
- a required header that is repeated, also in another case, or whose name HTTP does not allow

Use `extraImports` on an operation when only that generated operation needs an import.

### Idempotency keys

Mark creates and once-only actions with `.idempotent()` so each request carries an `Idempotency-Key` header. The server keeps each key with its first response and answers a repeat with that stored response. A client generates the key once per user intent and sends the same key on every retry, including retries replayed from an offline queue.

```swift
let projectId = ApiParameter.path("project_id", .int64())
let archive = ApiOperation.post(name: "archive", path: .relative("/projects/{project_id}/archive"), parameters: [projectId], request: nil)
    .idempotent()          // the key is required

let notify = ApiOperation.post(name: "notify", path: .relative("/notifications"), request: message.asRef)
    .idempotent(.optional) // the key may be omitted
```

The key is the `ApiParameter.predefined.idempotencyKey` header parameter, a string exposed as `idempotencyKey`. Marking an operation again replaces its key.

- Swift, Kotlin Multiplatform, Android and TypeScript clients take `idempotencyKey` as a request parameter: non-optional when required, optional when not. The client sends exactly the key it is given, so a retry that passes the same key sends the same header.
- Spring Boot passes the key to the service as `idempotencyKey` on the generated request type. A request without a required key is answered 400 before the service is called. Storing keys and replaying responses is the service's job.
- Vapor passes the key to the service the same way and answers 400 to a request without a required key before the service is called.
- The Express backend passes the key to the handler as `input.idempotencyKey`. A request without a required key fails input validation with `GeneratedValidationError` (phase `input`) before the handler is called; the application's error middleware chooses the response, typically 400.
- OpenAPI documents the header on the operation.

## REST Resource Shorthand

`ApiRestResource` and `ApiRestResourceGroup` generate conventional create, update, patch, delete, get, and list operations from one resource declaration. A group without a `name`, the default, generates an unnamed module: its services are not nested under a module name, and the Swift client's `ApiModules` offers them as `module`.

```swift
let project = ApiTypeSchema.object(
    typeName: "Project",
    properties: [
        .string("name"),
        .string("description").optional
    ]
)

let adminModule = ApiRestResourceGroup(
    name: "Admin",
    resources: [
        ApiRestResource(
            dataType: project,
            metadataProperties: [
                .date("createdAt"),
                .date("updatedAt")
            ]
        )
    ]
)
.module()
```

Default generated operations:

- `POST /project`: create.
- `PUT /project/{project_id}`: update.
- `PATCH /project/{project_id}`: patch.
- `DELETE /project/{project_id}`: delete.
- `GET /project/{project_id}`: get.
- `GET /project`: list.

The patch model is only generated for a resource with a patch operation. Enums and objects that the resource's model declares inline can be used like registered ones: the patch model uses the original's type, such as `Project.Status` in Swift and Kotlin.

A patch sends only what changes: an unmodified field is left out, a deleted one is `null`, and a modified one is its plain value in the usual wire form. The clients wrap each field of the generated `Patched…` model in a `PatchableValue` with those states. In TypeScript, where an optional field may also be left out when it is unmodified:

```ts
await api.adminModule.projectApi.patch({
    projectId: 1,
    body: {
        name: { state: "modified", value: "Apollo" },
        description: { state: "modified", value: null }
    }
});
```

Servers and OpenAPI refuse a body that breaks the rules of a property: a `boolLiteral` only takes its fixed value, in every model, and an `.omittable` property of a `Patched…` model is never `null`. The value of any other property may be `null`, also of a required one, and the handler decides what that means.

For paged list operations, the generated response is `PagedResults<IdentifiedResource>`. For non-paged lists, the response is `[IdentifiedResource]`.

The Swift and Kotlin clients also generate a next-page call for each operation that returns `PagedResults`. They resolve the page's `next` value against the base URL, so `/v1/project?page=2` and `project?page=2` both work. They send the operation's headers and cookies, `Authorization` included, and the default headers only when `next` stays on the scheme, host and port of the base URL.

Conventional resource operations remain unsecured by default. Set `security: .secured` on a resource to add authorization parameters to its conventional operations. Custom `subOperations` keep all their own settings, such as security, `.backendOnly()`, public errors and multipart options. They are generated under the resource id path unless they use an absolute or runtime path, which inherits no path parameters.

Configure common conventions in one declaration:

```swift
let users = ApiRestResource(
    dataType: user,
    identifier: .uuid("id", pathParameterName: "user_id"),
    operationTypes: .readOnly,
    path: "/users",
    security: .secured
)
```

The typed identifier configures both the model property and path parameter representation, and generated code calls the property `id`. To give it another name, pass `identifierProperty: .int64("project_id", propertyName: "projectId")` and its `identifierPathParamType` instead. The Swift client and Vapor models are then `Identifiable` by that property, unless the model has an `id` of its own. The Kotlin models implement `Identifiable` only by a property called `id`. UUID identifiers use UUID model properties and string path parameters. `metadataProperties` defaults to empty. `.readOnly` selects get and list; `.crud` retains the conventional six operations. For explicit list behavior, use `.list(pagination: .array)` or `.list(pagination: .pagedResults)`. To generate selected operations only, list them, such as `operationTypes: [.create, .retrieve]`. Path overrides also apply when nesting resources; model names and generated type names stay independent of URL paths.

A resource can use a model that is registered elsewhere, such as in the `references` of the group or the package: pass `dataType: project.asRef`, and the resource only declares its identified, patched and `Id…` types.

The model of a resource can also be a dynamic object. Its identified form is another dynamic object with the same variants, whose extra properties start with the identifier and end with the metadata properties. For a `Shape` with the type in `kind` and the payload in `size`, `GET /shape/1` returns:

```json
{ "id": 1, "kind": "circle", "size": { "radius": 2.5 } }
```

A dynamic object has no patched form: `PATCH` takes a whole one, like `POST` and `PUT`.

## Generate Multiple Targets from One Model

Use one base `ApiPackage`, then call `output(to:)` for each destination. Copies retain model identities and reference scopes. Generator options remain target-specific.

```swift
import Foundation
import GeneratorModels
import SwiftApiGenerator
import TypeScriptApiGenerator
import OpenApiYamlGenerator

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)

let basePackage = ApiPackage(
    name: "Example",
    targetDirUrl: root.appendingPathComponent("generated/swift"),
    modules: [
        adminModule
    ]
)

try ApiPackageGenerator(package: basePackage).write()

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

The sample executable in `samples/cli` uses this pattern for Swift, Kotlin Multiplatform, Android, Spring Boot, TypeScript, OpenAPI, and Vapor output.

## API Majors

A breaking change starts the next API major, served under its own path prefix such as `/api/v2` while the previous major keeps being served under `/api/v1`. Declare the majors an operation belongs to with `versioned(_:)`. An operation without majors is unversioned: every major serves it at its declared path, for example a `GET /api/meta` endpoint reporting which majors the server supports.

```swift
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

Diverging types may share a name, such as `Product` above, because each major's code keeps them apart: `v1catalog.products.models.Product` in Spring Boot, `V1CatalogProductsProduct` in Vapor and `V1CatalogProduct` in Express. Use `ApiMajor(3)` past the predefined `.v1`, `.v2` and `.v3`.

Resolve the majors before generating code:

- `package.major(.v1)` returns the contract of one major: its operations move under `/api/v1`, unversioned operations keep their path, and operations and types only other majors use are removed. Generate each client and each OpenAPI description from it. Client and OpenAPI generators refuse a contract whose majors are not resolved.
- `package.allMajors()` returns one contract serving every major: each major's operations move into a copy of their module named after the major (`V1Catalog`, `V2Catalog`). A type several majors use moves to the package references so its generated name, such as `ProductCategory`, outlives any major. When another type there has that name, it stays in its module or service instead, such as `CatalogProductCategory` in Vapor. Types of the package that share a name move into a module of the one major that uses each, such as `V1` and `V2`, or into the copies of a module without a name, which have these names. The Spring Boot, Vapor and Express generators apply it themselves, so one server serves every major from the unresolved contract.

Both take a `pathPrefix`, `/api` by default, placed before the major segment. Slashes around it make no difference: `/api/` is the same as `/api`, and `/` the same as no prefix. Absolute and runtime paths are not prefixed. Server generators resolve with the default prefix; to serve another one, pass `package.allMajors(pathPrefix:)` to the server generator, which leaves an already-resolved contract unchanged.

An app carries one client per major the server still serves. Generate each into its own place so both can be used side by side, and let the older major's client use the newer one's runtime:

```swift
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

- Swift: one target per major, imported side by side and qualified by module (`ApiV1.CatalogProductsApi`, `Api.CatalogProductsApi`). Every major uses the RoundTrip library's runtime.
- Kotlin Multiplatform and Android: one base package per major. Clients may share a source root as long as neither base package contains the other: each generator only removes stale files inside its own base package. `runtimePackage` points a client at another client's runtime, so it generates none and its services take the same `RestClient`. A Kotlin Multiplatform client's `objCNamePrefix`, such as `V1`, prefixes the Swift names of its types (`V1CatalogProductsProduct`), so both majors can be exported in one iOS framework; see [Swift names](#swift-names).
- TypeScript: one source directory per major, which may sit inside another client's, such as `src/api/v1` inside `src/api`: each generator writes its files directly into its source directory and only removes stale generated files there, never in subdirectories. `runtimeModule`, relative to the source directory, points a client at another client's `runtime.js`, so its services take the same `ApiClient`. A v1 client inside a standalone package's source directory is compiled with it.

With a shared runtime, one client instance serves every major: the Swift `RestClient`, the Android `RestClient`, the Kotlin Multiplatform `KtorRestClient`, and the TypeScript `ApiClient`. Kotlin clients decode with the serializer that each operation passes in its `ApiResponseType`, so majors whose types share names, such as `Product`, still decode their own shape. The repository sample serves both catalog majors from Spring Boot, Vapor and Express, and uses a v1 and a v2 client side by side, on one runtime, in the Swift, Kotlin Multiplatform, Android and TypeScript samples.

## Standalone and Existing Projects

Kotlin Multiplatform, Android, Spring Boot, TypeScript, and Vapor options expose named factories. `.standaloneProject(...)` retains the existing default scaffolding. `.existingProject(...)` emits generated sources and runtime support while the host owns project configuration:

```swift
try TypeScriptApiPackageGenerator(
    package: basePackage.output(to: root.appendingPathComponent("web-app")),
    options: .existingProject(sourceDirectory: "src/api", flavor: .tanStackQuery)
).write()
```

Use the full initializer with `layout: .existingProject` when you need additional configuration, such as a custom overwrite policy or optional mocks. Fluent mapping overrides preserve the selected layout.

Generated TypeScript, for the client and for Express, compiles with `strict` and with these options of the host's `tsconfig.json`, in any combination:

- `verbatimModuleSyntax`
- `erasableSyntaxOnly`
- `noUnusedLocals` and `noUnusedParameters`
- `exactOptionalPropertyTypes`
- `noPropertyAccessFromIndexSignature`
- `noUncheckedIndexedAccess`
- `noImplicitOverride`

With `exactOptionalPropertyTypes`, an optional property of a model, a request or the options still accepts `undefined`, which means the same as leaving it out. The samples and every edge-case contract are compiled with these options, which are listed in `samples/tsconfig.strict.json`.

| Target | Existing-project source location, relative to `targetDirUrl` | Host-owned setup |
| --- | --- | --- |
| Kotlin Multiplatform | `src/commonMain/kotlin/<basePackage>` | Existing module Gradle configuration and dependencies |
| Android | `src/main/kotlin/<basePackage>` | Existing module Gradle configuration, manifest, dependencies |
| Spring Boot | `src/main/kotlin/<basePackage>` | Gradle configuration and application entry point |
| TypeScript | Configured `sourceDirectory` | `package.json`, `tsconfig.json`, root exports, flavor dependencies |
| Vapor | `Sources/<moduleName>` | Manifest, `configure.swift`, run target, Dockerfile |

For Kotlin Multiplatform and Android, point `targetDirUrl` at the existing module root. For Vapor, register the generated routes from your application's configuration. Existing-project mode does not delete earlier standalone scaffolding, including the application class of Spring Boot and the `src/app.ts` of Express; remove any obsolete project files deliberately when migrating layouts.

Standalone TypeScript client and Express projects also support custom directories such as `src/client` and `lib/client`, with matching imports, package exports and compiler paths. The generators reject paths that collide with their own files.

## Swift Client Integration

The Swift client generator writes only source files into `targetDirUrl`. The generated package manifest stays under your control.

Minimal consuming package shape:

```swift
// GeneratedApi/Package.swift
// swift-tools-version:6.4
import PackageDescription

let package = Package(
    name: "GeneratedApi",
    platforms: [
        .iOS(.v18),
        .macOS(.v15)
    ],
    products: [
        .library(name: "GeneratedApi", targets: ["GeneratedApi"])
    ],
    dependencies: [
        .package(url: "https://github.com/modern-swift-dev/roundtrip-swift.git", from: "3.0.0")
    ],
    targets: [
        .target(
            name: "GeneratedApi",
            dependencies: [
                .product(name: "RoundTrip", package: "roundtrip-swift"),
                .product(name: "RoundTripREST", package: "roundtrip-swift")
            ],
            path: "Sources/GeneratedApi"
        )
    ],
    swiftLanguageModes: [.v6]
)
```

Add any additional modules listed in `ApiPackage.imports` to your target dependencies. The generator adds the required `Foundation`, `RoundTrip`, and `RoundTripREST` imports automatically, plus `FoundationNetworking`, which holds `URLRequest` and `URLSession` on Linux; the consuming manifest must still declare the RoundTrip products.

Generated clients require roundtrip-swift 3.0.0 or later.

A relative operation path is appended to the path of the base URL: `/users/{id}` on `https://example.com/v1` gives `https://example.com/v1/users/42`. Before roundtrip-swift 2.0.0 it replaced that path, so if your base URL has a path that your operation paths repeat, remove it from one of them. Headers that an operation sets, `Accept` and `Content-Type` included, win over those of the client's `DefaultHttpHeaderProvider`.

A file, multipart or binary upload uses the method of its operation, and its `Accept` header is the media type of the response. Declare an `Accept` or `Content-Type` header parameter to let the caller choose instead: the value is sent as given, and an optional parameter left at `nil` falls back to the type of the contract. A body with a wildcard type, such as `image/*`, has no such type, so its `Content-Type` parameter is always required. Two values of a multipart request are fixed: its `Content-Type`, which contains the boundary of the parts, and an `Accept` of `*/*`, also the one of an operation without a response, which roundtrip-swift sends as `application/json`.

Generated clients build on Apple platforms and Linux. The generator imports `Combine` and `FoundationNetworking` behind `#if canImport`, because each exists on only one of them. On Linux, `ApiModules` has no `errorSubject`, because roundtrip-swift's error publisher needs Combine, so API errors are only thrown. To build on Linux, list in `ApiPackage.imports` and an operation's `extraImports` only modules that exist there.

### Event streams

Each event-stream operation generates an `Event` enum next to its `Request`, with one case per stream event, named after the event's mapped name. Events with data carry the decoded value; events without data have no associated value. The service method opens the stream through the same `RestClientProtocol` as other operations, so it uses the base URL, default headers, API key, server trust policy and access-token refresh of ordinary requests:

```swift
let events = try await api.generateReport(request: .init(body: reportRequest))
for try await event in events {
    switch event {
        case let .progress(progress): print(progress.percent)
        case let .rowReady(row): print(row)
        case let .completed(summary): print(summary)
        case let .failed(failure): print(failure)
    }
}
```

The method returns once success headers arrive. A status outside the operation's acceptable statuses throws `ApiError.invalidStatusCode` with the response body, as other operations do. Event data is decoded with the client's JSON decoder. Events with a name the operation does not declare are skipped. A declared event whose data does not decode ends the stream with `ApiError.responseDecodingFailed`. Cancelling the iterating task closes the connection.

A resumable operation's `Request` has an optional `lastEventId`, sent as the `Last-Event-ID` header unless it is empty, and its stream yields `StreamMessage<Event>` values that carry the event and the stream's last event `id`. The client never reconnects on its own; to resume, open the stream again with the last `id` you received.

The Swift client does not support event streams on multipart or file upload operations, and rejects them at generation time.

#### Streams that are cut off

A server that fails in the middle of a stream closes the connection without ending the response, and clients report an error. On Apple platforms, the Swift client cannot always tell: over HTTP/1.1, `URLSession` takes a connection that closes between two chunks of the response for the end of it, and the stream ends without an error.

| Server | The Swift client on Apple platforms | The Swift client on Linux |
| --- | --- | --- |
| Express | reports an error, unless a proxy is in between | reports an error |
| Vapor, Spring Boot | sees the end of the stream | reports an error |

Express closes the connection inside a chunk, which `URLSession` reports. The web servers of Vapor and Spring Boot only write whole chunks, and so do proxies such as nginx. Ktor's Darwin engine also uses `URLSession`, so expect the same of the Kotlin Multiplatform client there.

So when a stream has an end, declare an event for it, such as `completed`, and treat a stream that ends without it as cut off:

```swift
var isComplete = false
for try await event in events {
    if case .completed = event {
        isComplete = true
    }
}
guard isComplete else {
    throw ReportError.cutOff
}
```

For a live stream, treat every end as a lost connection, and open the stream again. When a stream does end with an error on Apple platforms, the events that arrived just before the failure can be missing. A resumable stream sends them again when you open it with the last `id` you received.

### Message channels

Each message-channel operation generates `ClientMessage` and `ServerMessage` enums next to its `Request`, with one case per channel message, named after the message's mapped name. The service method opens the channel through `RestClientProtocol.webSocket(request:)`, so it uses the base URL, default headers, API key, server trust policy, access-token refresh and error publisher of ordinary requests, and sends header parameters and `Authorization` as real headers. It returns a `MessageChannel<ClientMessage, ServerMessage>` once the server accepts the handshake:

```swift
let channel = try await api.chat(request: .init(roomId: "lobby", nickname: "ada"))
try await channel.send(.say(ShowcaseWebSocketsApi.ChatDraft(requestId: "r1", text: "hello")))
for try await message in channel {
    switch message {
        case let .message(message): print(message.text)
        case .roomClosing: channel.close()
        default: break
    }
}
```

A refused handshake throws `ApiError.invalidStatusCode`, without a body. Messages are JSON text frames coded with the client's encoder and decoder. Iteration skips message types the operation does not declare and ends normally when either side closes the channel with `1000`, for example after `close()`. Otherwise it throws `MessageChannelError`, which carries the close code and reason: the channel closes with `1007` when a declared message does not decode, with `1003` on a binary message, and with `1008` when more messages wait than the incoming buffer holds. A server message over 1 MiB, the fixed limit of roundtrip-swift's `WebSocketConnection`, ends iteration with close code `1009`, and a connection that fails without a close frame with `1006`. Cancelling the iterating task closes the channel. `send(_:)` throws once the channel closed, and concurrent sends go out in the order they were made. The channel never reconnects.

Each channel buffers 64 server messages by default. Set another size when creating the service API:

```swift
let api = ShowcaseWebSocketsApi(client: client, incomingMessageBufferSize: 256)
```

The server may not receive the close code the client ends a channel with. `URLSessionWebSocketTask` closes the connection right after it sends the close frame, so a server that is still sending at that moment can lose the frame and see an abrupt disconnect (`1006`). This is most likely when the client closes with `1008`, because the server is then sending faster than the client reads. The client's own `MessageChannelError` always carries the right code.

Recommended setup:

- Generate into a directory that contains only generated Swift files.
- Keep `Package.swift` and hand-written adapters outside `targetDirUrl`.
- Run the generator before `swift build` in CI.
- Run `swift test` or `swift build` for the consuming package after generation.

## Kotlin Multiplatform Client Integration

Use `KotlinApiPackageGenerator` for a generated KMP client project.

```swift
import KotlinApiGenerator

try KotlinApiPackageGenerator(
    package: kotlinPackage,
    options: KotlinGeneratorOptions(
        basePackage: "com.example.api",
        gradle: KotlinGradleOptions(
            projectName: "example-api",
            moduleName: "generated-api",
            namespace: "com.example.api",
            group: "com.example",
            version: "1.0.0"
        ),
        generateRuntime: true,
        generateKoinModule: true
    )
).write()
```

By default this writes a Gradle project with module `generated-api`, source under `generated-api/src/commonMain/kotlin`, runtime files, models, operation builders, API services, and Koin wiring.

Integration choices:

- Standalone generated project: publish the generated module to your internal Maven repository.
- Included build: include the generated project from an app Gradle build.
- Monorepo module: generate into a checked-in module directory and wire it from your root `settings.gradle.kts`.

An app needs no other dependency for the types in the client's public API: the generated project passes on Ktor's client core, coroutines, datetime, serialization and Koin.

Use `KotlinGradleOptions(overwritePolicy: .neverOverwriteExisting)` if you want generation to fail instead of replacing existing files.

The generated project builds for Android and for iOS: the `iosArm64` and `iosSimulatorArm64` targets each build a framework that Swift imports as `Api`, and `iosMain` depends on the Ktor Darwin engine. `KotlinGradleOptions(iosFrameworkName:)` renames the framework; the name must be an ASCII identifier. Frameworks link only on macOS with Xcode. With `.existingProject(...)`, the host project declares its own targets. CI builds the repository sample on macOS, including the debug build of both frameworks, and runs its host tests.

`KtorRestClient` and `apiKoinModule` decode response bodies with `JsonBodyCodec` unless given another `BodyCodec`. It decodes JSON with the serializer in the operation's `ApiResponseType` and a `Json { ignoreUnknownKeys = true }`; pass `JsonBodyCodec(json = …)` to decode with another `Json`.

`KtorRestClient` encodes JSON request bodies itself, so an `HttpClient` without plugins is enough and a `ContentNegotiation` plugin has no effect on them. An unset `.omittable` property is left out of request bodies and channel messages, and an `.optional` property that is `null` is sent as `null`.

The standalone project also configures Android host tests (`withHostTest {}`) with kotlin-test, kotlinx-coroutines-test and a Ktor CIO server, so handwritten tests in `generated-api/src/androidHostTest/kotlin` can exercise the client over real HTTP. Generation never overwrites those files because they have no managed header.

### Mocks

Set `generateMocks: true` to write `ApiModulesMocks.kt` into the `testing` package below the base package. It has a mock of every service, such as `CatalogProductsApiMock`, that records its calls and answers through a handler. A handler throws until the test sets it. Event-stream handlers do not suspend and return the operation's `Flow`. Message-channel handlers return a `TestMessageChannel`, which records the client messages in `sent` and plays the server's side with `emit` and `close`. `ApiModulesMocks` creates all mocks in `setUp()`, resets them in `tearDown()`, and passes them to the generated `ApiModules`:

```kotlin
val mocks = ApiModulesMocks().apply { setUp() }
mocks.catalogProductsApi.getHandler = { throw ApiError.InvalidUrl }

val viewModel = ProductViewModel(mocks.apiModules)
```

The mocks are part of the module's main sources, so that tests of other modules can use them. The option is off by default.

### Errors

Every `ApiError` a call throws is also published once on the client's shared `errors` flow. These are the failures the generated runtime detects: a missing API key, an invalid path value or header value, a missing next page, a missing required part, and an unexpected status. `errors` keeps the latest 64 errors for a slow collector and drops older ones, so observing it never delays a call. Failures of the Ktor engine, of your providers and of the `BodyCodec` reach the caller as their own exceptions and are not published.

### Kotlin type names

This applies to every Kotlin target. A model, event, message or dynamic-object variant keeps the name the contract gives it, even when Kotlin, a library or another model has a type of that name. A file that needs both imports one of them under another name:

```kotlin
import com.example.api.orders.shared.Item as SharedItem

data class Item(
    val parent: SharedItem,
)
```

The runtime and the models in `ApiPackage(references:)` share the base package, so a package model cannot have the name of a runtime type, such as `ApiError` or `ApiResponse` in the clients; generation fails and names the type. Declare that model on a module or service instead, or set `runtimePackage` to use the runtime of another client.

Some names change or are refused, in every Kotlin target:

- Generated types have members named `Companion` and `Serializer`, so an enum value, dynamic-object variant, event or message with one of these names becomes `Companion_` or `Serializer_`. Its wire value does not change.
- A model or inline type cannot be named `Companion`, and an inline type of a dynamic object cannot be named `Serializer`. Generation fails and names the type.
- An integer enum value without a name is called `_1`, or `Minus1` when it is negative.
- An object can use one inline type in several properties, as long as they share the same `ApiTypeSchema` value. Two different inline types of an object cannot have the same name.
- An `id` in the `extraProperties` of a dynamic object is the object's identifier when its payloads are `Identifiable`. Without it, the identifier is made of the variant's and the payload's. A dynamic object that supports garbage is not `Identifiable` when its `id` is required and not a string, because an unknown object may not have one.
- Two services cannot generate the same type: rename one of `User.GroupItems` and `UserGroup.Items`, which are both `UserGroupItems`.
- The base package cannot contain a Kotlin keyword, as in `in.acme.api`.

### Swift names

Kotlin/Native exports each class under its simple name and appends underscores to later classes of the same name, in declaration order, so adding an operation could rename existing types in Swift. Generated declarations set their own Swift and Objective-C name with `@ObjCName`, prefixed by the module and service they are generated in:

| Kotlin declaration | Swift name |
| --- | --- |
| `com.example.api.catalog.products.GetOperation` | `CatalogProductsGetOperation` |
| `com.example.api.catalog.products.models.Product` | `CatalogProductsProduct` |
| `com.example.api.catalog.shared.ProductCategory` (a module's shared model) | `CatalogProductCategory` |
| `com.example.api.AuditStamp` (a package-level model) | `AuditStamp` |
| `CatalogProductsApi`, `CatalogProductsApiService`, `CatalogApiModule`, `ApiModules` | unchanged |

Nested types follow the type they are nested in, such as `CatalogProductsGetOperation.Request`. Generation fails when two types would get the same Swift name, such as the shared model `OrdersItem` of the module `Shop` and the model `Item` of its service `Orders`, and names both; rename one of them. `KotlinGeneratorOptions(objCNamePrefix:)` prefixes every one of these names, including the unchanged ones, for a client generated next to another, such as an older API major's. Runtime types and the file classes of top-level functions, such as `ApiKoinModuleKt`, keep their Kotlin names, so only one client in a framework should generate a runtime and a Koin module. Files that set a Swift name opt in to `ExperimentalObjCName` themselves. Kotlin/Native also appends underscores to a method whose selector another interface declares with other parameter types, such as `get(request:)` in every service, because one class could implement both interfaces. The generated framework sets the binary option `objcExportIgnoreInterfaceMethodCollisions`, since each API interface is implemented by its own service class, so service methods keep their names; with `.existingProject(...)`, set it on the host's framework. A class that implements two generated API interfaces whose methods share a name would then clash in Objective-C.

Service methods and the `errors` flows of `RestClient` and `ApiModules` carry `@NativeCoroutines`, so Swift calls them through KMP-NativeCoroutines. The runtime's other suspend functions and event decoders are called by the generated services rather than by Swift, and carry `@NativeCoroutinesIgnore`, so they keep Kotlin/Native's own export and the iOS build reports no KMP-NativeCoroutines warnings.

Swift cannot implement Kotlin suspend functions, so it cannot implement `ApiKeyProvider`, `BaseUrlProvider` or `DefaultHttpHeaderProvider`, nor omit arguments that have defaults. The runtime supplies, for each provider, a `Static…` implementation that returns a fixed value and a `Block…` implementation that runs a Swift closure for each request; the closure calls its completion's `complete(…)` once, from any thread. `KtorRestClient(baseUrlProvider:apiKeyProvider:defaultHttpHeaderProvider:)` creates a client on the platform's default Ktor engine, Darwin on iOS:

```swift
let client = KtorRestClient(
    baseUrlProvider: StaticBaseUrlProvider(baseUrl: "https://api.example.com"),
    apiKeyProvider: BlockApiKeyProvider { completion in
        Task { completion.complete(apiKey: await tokens.current()) }
    },
    defaultHttpHeaderProvider: StaticDefaultHttpHeaderProvider(headers: [:])
)
let products = CatalogProductsApiService(client: client)
```

A closure that never calls `complete` leaves the request waiting until it is cancelled. The repository sample's `samples/kotlin/swift/ApiUsage.swift` type-checks against the sample's iOS framework, with warnings as errors.

### Event streams

An event-stream operation nests a sealed `Event` interface in its operation object (`GenerateReportOperation.Event`), with one data class (`val data: T`) per event that carries data and one data object per data-less event, each named after the event's mapped name. Generation fails when an event class would be named `Event`, like the interface. Its service method is a non-suspending function that returns a cold `Flow`:

```kotlin
fun generateReport(request: GenerateReportOperation.Request): Flow<GenerateReportOperation.Event>
fun watchNotifications(request: WatchNotificationsOperation.Request): Flow<StreamMessage<WatchNotificationsOperation.Event>>
```

- The request starts when the flow is collected, including API key resolution, and cancelling the collector closes the connection.
- A status outside the acceptable statuses throws `ApiError.UnexpectedStatusCode` from `collect` and is also published on `errors`, like other operations. Its `response` holds the status, headers and body the server sent.
- Event data is decoded with the client's `BodyCodec`, using the event's `ApiResponseType`. A declared event that fails to decode ends the flow with the codec's exception; an undeclared event name is skipped.
- A transport failure after the first event ends the flow with the engine's exception. The Darwin engine may [not see one](#streams-that-are-cut-off).
- Resumable operations add `lastEventId: String? = null` to the request, sent as `Last-Event-ID`, and emit `StreamMessage(event, id)`, where `id` is the last event ID the server sent, carried forward. The client never reconnects on its own and ignores `retry:`.
- A stream whose response headers or next bytes do not arrive within `eventStreamIdleTimeout` (a `kotlin.time.Duration`, 60 seconds by default) ends the flow with Ktor's `SocketTimeoutException`. Keep-alive comments count as bytes, so a server that sends them more often than the timeout keeps the stream open. Set it with the `eventStreamIdleTimeout` parameter of `KtorRestClient` or `apiKoinModule`; it must be at least one millisecond, and `Duration.INFINITE` disables it. A timer covers the wait for the response headers, and the read loop enforces the timeout with `withTimeoutOrNull` around each read, because engine socket timeouts are not supported by every engine and OkHttp's default 10 second read timeout would close a stream between keep-alive comments; stream requests therefore disable Ktor's request and socket timeouts and need no `HttpTimeout` plugin.
- The generated runtime parses `text/event-stream` itself (`ServerSentEventParser`) and passes events through a `channelFlow` without a buffer: Ktor 3.5.0 runs a streaming response block on the engine's dispatcher on native and JS (and on the JVM with `-Dio.ktor.client.statement.useEngineDispatcher=true`, the default from Ktor 4), where a plain `flow` must not emit. The standalone project's host tests set that property, so they cover the native path.
- `RestClient.eventStream` has a default implementation, so a `RestClient` written before event streams still compiles. Collecting a stream operation through such a client fails with `UnsupportedOperationException("event streams need a RestClient that implements eventStream")`; `KtorRestClient` implements it. A real default is not possible, because the other `RestClient` members return the whole response body.
- Ktor 3.5.0 delivered `bodyAsChannel()` incrementally and closed the connection when the collector stopped early with the OkHttp and CIO engines on the JVM, with the Darwin and CIO engines on macOS native, and with the Darwin engine on an iOS 27.3 simulator (iPhone 17 Pro, `iosSimulatorArm64`, Kotlin 2.4.0, Xcode 27.3). Each engine was checked against a local server that sent the second event only after the client had confirmed receipt of the first. On the iOS simulator the check ran the generated `KtorRestClient.eventStream` and also confirmed the idle timeout. Other engines were not checked.

### Message channels in Kotlin Multiplatform

The app owns the `HttpClient` it passes to `KtorRestClient`, and closing it also ends the client's message channels: `incoming` and `send` throw a `MessageChannelClosedException` with code `1006`, and opening another channel fails the same way.

## Native Kotlin Android Client Integration

Use `KotlinAndroidApiPackageGenerator` for an Android library built with Retrofit, OkHttp, kotlinx.serialization, and coroutine `suspend` services.

```swift
import KotlinAndroidApiGenerator

try KotlinAndroidApiPackageGenerator(
    package: androidPackage,
    options: KotlinAndroidGeneratorOptions(
        basePackage: "com.example.api",
        gradle: KotlinAndroidGradleOptions(
            projectName: "example-android-api",
            moduleName: "generated-api",
            group: "com.example",
            version: "1.0.0",
            artifactId: "example-android-api"
        ),
        generateRuntime: true,
        generateKoinModule: false,
        generateMocks: false
    )
).write()
```

The generated module uses `src/main/kotlin`, an Internet-permission manifest, AGP 9.5.3 built-in Kotlin, compile SDK 37, and minimum SDK 23. Its version catalog pins Retrofit 3.0.0 and OkHttp 5.5.1; `KotlinAndroidGradleOptions` exposes dependency versions. Kotlin and the serialization compiler plugin share one version. Java 17 bytecode, a Java 21 toolchain, and core library desugaring support the minimum Android version. The project includes ktlint configuration and a Maven `release` publication. ktlint checks handwritten tests and build scripts; generated main sources are excluded, with their deterministic formatting covered by generator tests.

Create a client with an app-owned `OkHttpClient` and suspend configuration providers:

```kotlin
val client = createRestClient(
    httpClient = OkHttpClient(),
    baseUrlProvider = BaseUrlProvider { "https://api.example.com" },
    apiKeyProvider = ApiKeyProvider { tokenStore.currentToken() },
    defaultHttpHeaderProvider = DefaultHttpHeaderProvider {
        mapOf("Accept-Language" to "en")
    },
    json = Json { ignoreUnknownKeys = true },
)
```

Pass this client to the generated service implementation. Each service interface exposes suspend functions with named, typed parameters and request bodies, including schema defaults. Typed responses return `ApiOperationResult<T>`: `value` contains the decoded model, and `response` retains status, headers, MIME type, and body bytes. Binary and bodyless operations return `ApiResponse`. Calls enforce the operation's declared acceptable statuses, including explicitly accepted non-2xx responses; coroutine cancellation propagates to the caller. Every failed call throws an `ApiError`, which the client's shared `errors` flow also publishes once: `InvalidRequest`, `Transport` and `Decoding` carry the original exception as their `cause`, including one your providers throw. A message channel that fails after it opened throws from `send` and `incoming` only. `errors` keeps the latest 64 errors for a slow collector and drops older ones, so observing it never delays a call.

Event-stream operations return a cold `Flow<XOperation.Event>`, where `Event` is a sealed interface with a data class per event that carries `data`, and a data object per event without data. Resumable operations take an optional `lastEventId`, sent as `Last-Event-ID`, and return `Flow<StreamMessage<Event>>` whose `id` is the last event ID received. Collecting the flow opens the connection; errors before the first event throw the usual `ApiError` from `collect`. The runtime parses the stream on `Dispatchers.IO` without an SSE library, skips undeclared event names, ends the flow with `ApiError.Decoding` for an undecodable payload and `ApiError.Transport` when the connection drops, ignores `retry:`, and never reconnects. Cancelling the collector cancels the OkHttp call. Stream calls use `eventStreamIdleTimeout` (default `60.seconds`) as their read timeout: a stream that receives no bytes for that long fails with `ApiError.Transport`. Keep-alive comments count as bytes, so a server must send one more often than the timeout. The call timeout stays disabled, so a healthy stream can stay open indefinitely. Pass `eventStreamIdleTimeout` to `createRestClient(...)` or `apiKoinModule(...)` to change it. It must be between one millisecond and `Int.MAX_VALUE` milliseconds (about 24.8 days), the range OkHttp accepts, or `Duration.INFINITE` to disable it; a value that rounds down to zero is rejected rather than silently disabling idle detection. A `RestClient` implementation that predates streams still compiles without overriding `stream`. Collecting one of its event-stream operations throws `UnsupportedOperationException`, because a buffered `execute` cannot deliver an open-ended stream.

Set `generateKoinModule: true` to generate `apiKoinModule(...)` bindings for services and module aggregates. Koin is optional; direct client construction works without it. Set `generateMocks: true` to generate service mocks with suspend handlers, recorded calls, and `resetMock()` support. Event-stream mocks use non-suspending handlers that return the operation's `Flow`. Both options default to `false`.

File operations accept `ApiUploadSource.Bytes`, `ApiUploadSource.FileSource`, or `ApiUploadSource.ContentUri`. For example:

```kotlin
val upload = ApiUploadSource.ContentUri(uri, context.contentResolver)
// Pass upload as the generated file operation's body argument.
```

The runtime streams file and content-URI uploads, opens and closes each input stream, and supports unknown content lengths. The app supplies the `ContentResolver`, obtains and retains any required URI permission, and owns the `OkHttpClient` lifecycle. Upload operations expose an optional progress callback. Multipart parts support the same upload sources.

Generate and build the checked-in Android sample using the repository's Gradle 9.9.4 wrapper and an installed Android SDK:

```sh
(cd samples && swift run --package-path cli cli --android-only)
./samples/kotlin/gradlew -p samples/android build
```

For a separate generated project, use Gradle 9.9.4 or provision its wrapper. Publish the release artifact to Maven or include the generated module in your Android build. Managed-file protection and `KotlinAndroidGradleOptions(overwritePolicy: .neverOverwriteExisting)` follow the existing Kotlin generator's conventions.

## TypeScript Backend Integration

Use `TypeScriptBackendApiPackageGenerator` for an Express 5, Zod 4, Node 26, and TypeScript 7 backend package. Generated routes support secured, optional-authentication, and unsecured relative operations. They parse and validate wire input, convert it to a mapped DTO for an application-owned handler, validate and serialize the handler result, and strip undeclared fields at both boundaries.

```swift
import TypeScriptBackendGenerator

try TypeScriptBackendApiPackageGenerator(
    package: backendPackage,
    options: .standaloneProject(packageName: "example-backend")
).write()
```

The generated package exposes `registerGeneratedRoutes(app:handlers:)` from `src/generated/routes.ts`. Register it in an existing Express application after choosing the application's error boundary:

```ts
import express from "express";
import { registerGeneratedRoutes } from "./generated/routes.js";

const app = express();
registerGeneratedRoutes(app, {
    adminUsersCreate: async (input) => input
});
```

Authentication and request context remain application-owned. Supply a request policy for every secured or optional-authentication policy used by the package; registration fails when either required policy is missing. All registration checks, including those for schema bindings and multipart adapters, run before the first route is installed, so a failed registration leaves the application unchanged. An unsecured policy is optional, and unsecured handlers receive `undefined` when it is omitted.

```ts
const integration = {
    secured: {
        middleware: [requireSession],
        context: (_request, response) => ({
            user: response.locals.user,
            requestId: response.locals.requestId
        })
    },
    optional: {
        middleware: [loadOptionalSession],
        context: (_request, response) => ({
            user: response.locals.user ?? null,
            requestId: response.locals.requestId
        })
    },
    unsecured: {
        context: (_request, response) => ({ requestId: response.locals.requestId })
    }
};

const handlers: GeneratedHandlers<{}, typeof integration> = {
    adminUsersCreate: async (input, context) => saveUser(context.user, input)
};

registerGeneratedRoutes(app, handlers, undefined, { integration });
```

For each operation, policy middleware runs in declaration order, followed by context resolution, the route-local body parser, generated input validation, the endpoint handler, generated output validation, and response serialization. Middleware may finish the response without calling `next`, which prevents context resolution and business logic from running. Context types are inferred independently for secured, optional-authentication, and unsecured handlers.

Routes are registered most specific first, whatever the declaration order, because Express serves a request with the first route that matches. Paths are compared segment by segment from the left: a literal segment comes before one with a parameter, and `{id}.json` comes before `{id}`. With both `GET /users/{id}` and `GET /users/me` declared, `/users/me` always runs the policy and handler of the second. So does every other spelling of that path, such as `/users/%6De`: while the generated routes run, `request.url` has the path and query in the one encoding of [relative paths](#text-in-relative-paths). `request.originalUrl` keeps the target as sent, and so does `request.url` for what follows in the app. An operation without a registered handler has no route, so a less specific route that matches its path serves the request.

Application middleware, context resolvers, and endpoint handlers retain their original thrown errors. Express would continue with the request when the thrown value is empty (such as `undefined` or `null`), and skip the route when it is `"route"` or `"router"`, so these reach the error boundary as an `Error` with the thrown value as its `cause`. Generated input and output validation failures reach the Express error boundary as `GeneratedValidationError`, with `operationId`, `phase` (`"input"` or `"output"`), and `cause`. Install application error middleware after generated route registration to choose status codes, error codes, validation mappings, and response envelopes. Generated output is fully validated and serialized before its response headers are applied, and all headers are checked before the first one is set, so an error response carries none of them.

Operations with declared route parameters receive a typed input object containing each mapped parameter property and, when present, a `body` property. Path, query, header, and cookie values are read using their declared wire names; header lookup is case-insensitive. Cookies are matched by name first; only the matching value is read, without surrounding quotes, and percent-decoded once. Required values, scalar ranges, booleans, dates, times, enums, and comma-separated arrays are validated before the handler runs. Arrays and empty values follow [the rules of every generated server](#parameter-values-on-the-wire). An omitted optional value is `undefined`. Swift client initializer defaults are not applied when an HTTP parameter is omitted; only the declared requiredness controls whether omission is rejected or yields `undefined`.

Generated routes use `express.raw({ type: "application/json" })` and the generated `lossless-json` runtime so wide integer fields remain exact JSON numbers. Register the generated routes before installing a broad `app.use(express.json())` middleware; an earlier ordinary JSON parser would already have rounded wide integers. Narrow integer fields are range-checked before conversion to `number`. Every integer field accepts a number with a zero fraction, such as `1.0`. A body that is not valid UTF-8 is refused.

Mapped scalar fields use `Date` for ISO-8601 instants, `URL` for valid URL strings, and `Uint8Array` for padded base64 JSON values. The generated Swift client emits UTC instants such as `2026-09-21T12:34:56.123Z` (see [Dates and UUIDs on the wire](#dates-and-uuids-on-the-wire)), padded base64 such as `AQID`, `YYYY-MM-DD` calendar dates, and local `HH:mm:ss` values. UUIDs, calendar dates, and local times remain strings; invalid scalar formats are rejected at the generated route boundary. Raw binary request/response transport is a separate capability.

Nested DTO references, arrays, and string-keyed dictionaries are converted recursively between Swift property names and their wire names. Shared references are emitted once and reused across the package, module, and service declarations. Optional properties preserve the distinction between a missing value and `null`; nullable dictionary entries preserve their declared keys and values. Object fields that are not declared in the DTO are stripped recursively at the boundary, while dictionary entries remain data owned by the dictionary. A dictionary accepts only a JSON object, never an array, string or number.

A model can have any name, also one that `routes.ts` or `runtime.ts` exports, such as `AdminUsersCreateInput` or `StreamMessage`. `index.ts` then exports the model, and the type of the operation or the runtime is available from its own file. Two names are refused: a model named `PagedResults` in a contract that also has paged results, and two operations whose module, service and operation names join to the same handler name, such as `groupsList` of a `User` service and `list` of a `UserGroups` service.

Declared string and integer enums are validated at both HTTP boundaries using their wire values. String enum case identifiers may differ from those values; integer enum values are exact `bigint` values wherever they occur, in parameters as well as in bodies, so compare them with literals such as `1n`. Swift enum garbage tolerance is a client-side concern and does not enable unknown-value fallbacks in the generated backend. An enum property with a Swift initializer remains required unless the API property itself is optional.

Dynamic-object DTOs use the declared discriminator and variant raw values to select a type-safe payload. The primary payload key is preferred and the configured alternate key is accepted on input; responses always use the primary key. Embedded (`__self__`) payloads are decoded from the envelope and emitted alongside the discriminator. Unknown variants and malformed payloads fail validation, even when the Swift schema enables garbage tolerance; declared extra properties and dictionary contents remain available while undeclared fields are stripped.

Patch DTO wire values follow the Swift client contract: an omitted property is unchanged, a concrete property value is assigned, and `null` deletes it. Handlers receive those states type-safely as an omitted/`undefined` property or `{ state: "modified", value: ... | null }`; a handler may return `{ state: "unmodified" }` to omit a property from the response. Generated patch routes preserve nested wire-name mappings and keep ordinary optional fields and nullable dictionary entries separate from patch state.

Application-owned refinements and transformations are supplied as a third argument to `registerGeneratedRoutes`. Each operation may provide an `input` Zod schema, which receives the generated mapped DTO after structural decoding and may transform it into the handler's application type, and an `output` Zod schema, which receives the handler's application value and must transform it into the generated DTO before wire encoding:

```ts
const bindings = {
    adminUsersCreate: {
        input: userDtoSchema.refine((value) => value.displayName.length > 0).transform(toDomainUser),
        output: domainUserSchema.transform(toUserDto)
    }
};

const handlers: GeneratedHandlers<typeof bindings> = {
    adminUsersCreate: async (user) => saveUser(user)
};

registerGeneratedRoutes(app, handlers, bindings);
```

`GeneratedHandlers<typeof bindings>` infers the transformed handler input and return types from the schemas. Generated DTO projection still strips undeclared fields, preserves mapped names, and validates the final response. External references, also as the type of an enum parameter, and generic references are emitted as `unknown` placeholders and require the relevant operation binding; missing input or output bindings fail at route registration with an actionable error. Public errors have no binding, so the generator refuses one whose data has such a type; `PagedResults` of a declared model is fine, because the server validates it. Application code can compose generic factories such as `pagedResultsSchema(itemSchema)` inside those bindings, keeping custom schemas and transformations outside generated file ownership.

When an external or generic operation has a known application value shape, use the optional type parameters on `GeneratedOperationBinding<HandlerInput, HandlerOutput, WireOutput>` to make the binding contract compile-time checked. The input schema's transformed output must match `HandlerInput`, and the output schema's input and transformed output must match `HandlerOutput` and `WireOutput`; this also preserves nested generic arguments such as `PagedResults<string>`. The unparameterized form remains available for operations whose application shape is intentionally open, while runtime parsing is still required for every external or generic payload.

Run the complete backend validation workflow with:

```sh
swift test
ROUNDTRIP_BACKEND_RUNTIME_TEST=1 swift test --filter TypeScriptBackendGeneratorTests
swift build --package-path samples/cli
(cd samples && swift run --package-path cli cli --backend-only)
npm ci --prefix samples/typescript-backend --ignore-scripts
npm run --prefix samples/typescript-backend build
node samples/typescript-backend/test.mjs
```

The generated-package HTTP tests are opt-in because they install the reference Express/Zod dependency environment. The focused command runs strict TypeScript 7 compilation and every generated-package HTTP fixture, including the numeric/root-body matrix and all parameter locations and types.

The repository's executable backend sample is generated with:

```sh
(cd samples && swift run --package-path cli cli --backend-only)
npm ci --prefix samples/typescript-backend --ignore-scripts
npm run --prefix samples/typescript-backend build
node samples/typescript-backend/test.mjs
```

The sample's generated files live under `src/generated`; its handwritten `src/server.ts` owns server startup and handlers, while generated `src/app.ts` supplies the minimal Express application and route-registration bootstrap. Regeneration does not replace the server or HTTP test. Use `TypeScriptBackendGeneratorOptions.existingProject(sourceDirectory: "src/generated")` when the host already owns its package and bootstrap; in that mode only generated runtime, models, routes, and index files are written. Standalone mode owns the package manifest, TypeScript configuration, root export, and `createApp` bootstrap in addition to the generated sources. Hosts may pass `GeneratedRouteOptions.jsonBodyParser` (or install their own application middleware before registration) when parser behavior or ordering needs to differ; the default remains the lossless raw-body parser.

### Compatibility matrix

The executable sample and generated-package fixtures form the compatibility matrix below. Fixture names are Swift test method names in `TypeScriptBackendGeneratedPackageTests`; all assertions cross the public generated TypeScript or HTTP boundary.

| Shared mapping capability | Passing fixture |
| --- | --- |
| Standalone/existing layouts, deterministic preview, managed-file safety, stale cleanup | `TypeScriptBackendGeneratorTests` ownership and regeneration tests; `samples/generate.sh` checksum validation |
| String, bool, floating point, every signed/unsigned integer width and boundary | `generated package compiles and serves its route`; `generated package serves complete numeric and root body matrix` |
| Exact wide JSON numbers, nested arrays/dictionaries, and application transformations | `generated package compiles and serves its route`; sample `POST /profiles/{profile_id}/ledger` |
| UUID, ISO-8601 instant, URL, padded base64, calendar date, and local time | `generated package compiles and serves its route`; sample profile and ledger routes use the pinned Swift wire forms |
| Root primitive, array, and dictionary JSON bodies | `generated package serves complete numeric and root body matrix` |
| Nested objects, arrays, dictionaries, nullable entries, optional/null fields, and shared references | `generated package compiles and serves its route` |
| Mapped names, unpublished fields, and recursive private-field projection | `generated package serves complete numeric and root body matrix`; sample profile output removes geometry/payment values |
| String/integer enums, exact wide enum values, defaults, and invalid-value rejection | `generated package compiles and serves its route` |
| Dynamic primary/alternate/embedded payload layouts, mapped variant fields, extras, and invalid variants | `generated package compiles and serves its route` |
| External and generic runtime schemas, projection, transformed handler types, and incompatible bindings | `generated package compiles and serves its route` compile and HTTP fixtures |
| Three-state patch omission/assignment/deletion with nested and mapped fields | `generated package compiles and serves its route`; sample `PATCH /profiles/{profile_id}` uses Swift-compatible wire values |
| Every parameter location and datatype, comma arrays, path/cookie escaping, required/optional values | `generated package binds route parameters over HTTP` |
| GET/POST/PUT/PATCH/DELETE, JSON, bodyless, raw/file bytes, MIME types, statuses, and headers | `generated package preserves raw and bodyless transport`; `generated package serves complete numeric and root body matrix` |
| Secured/optional/unsecured policies, typed context, middleware/parser order, custom errors, and invalid-output rejection | `generated package integrates authentication context and application errors`; executable sample profile routes |
| Structured multipart required/additional parts and application upload rejection | `generated package serves structured and raw multipart requests`; sample profile-photo route |
| Repeated receipt parts requiring byte-exact raw multipart | `generated package serves structured and raw multipart requests`; sample `POST /receipts/raw` |
| Event streams: framing, data-less events, keep-alive, pre-stream errors, validation abort, event data bindings, disconnect cancellation and `Last-Event-ID` | `generated package serves event streams over HTTP`; sample `/showcase/events` routes |
| Message channels: framing, both unions, subprotocol headers, context middleware, size and buffer limits, pre-upgrade errors, unknown types, close codes, ping and disconnect cancellation | sample `/showcase/rooms/{room_id}/chat` channel, exercised over a real WebSocket by `samples/typescript-backend/test.mjs` |
| Absolute and runtime operation URLs | Skipped, see `generated backend excludes absolute and runtime operation paths`; the runtime receipt-image operation has no fabricated backend route |
| Swift protocols, imports, and value/reference implementation choices | Not applicable to the TypeScript runtime, per the accepted generation-boundary decision |

Raw and file-body operations use `Uint8Array` at the handler boundary. Bodies have a [size limit](#request-body-limits). Binary request bodies use `express.raw` with the declared MIME type; file requests accept any type, or none. A binary operation declaring `application/json` still remains raw and is not decoded as JSON. Existing applications may replace these parsers with `GeneratedRouteOptions.rawBodyParser`, while `jsonBodyParser` remains available for JSON routes. The route-local hooks make parser placement configurable, but an application-wide parser installed earlier has already consumed the bytes and cannot be undone; install broad parsers only after generated registration when their ordering would otherwise consume a declared raw body.

Binary responses preserve their exact bytes and declared MIME type. Return the bytes directly for the default status, or use `generatedResponse(value, { status, headers })` from `src/generated/runtime.ts` to select one of the operation's acceptable statuses and add response headers such as pagination metadata. Only objects made by `generatedResponse` are treated as responses; any other object is the response value. An unexpected status reaches the application's error boundary. `.none` operations and no-body statuses (`1xx`, `204`, `205`, and `304`) end without a response body while retaining headers. The backend has no route for an operation with an absolute or runtime path, as in the other servers.

Multipart operations use an application-owned adapter because upload middleware, limits, storage, and per-part validation differ between Express applications. The generated factory receives the operation identifier, all declared required part names, the maximum of each repeated part that has one, `maxParts`, and the [size limit](#request-body-limits) of the body, `maxBodySize`. Its middleware parses or stages the upload, and `read` returns every uploaded value as a map of part name to an array so additional names and repeated values are retained:

```ts
import type {
    GeneratedHandlers,
    GeneratedMultipartAdapterFactory
} from "./generated/routes.js";

type UploadedPart = {
    filename?: string;
    contentType?: string;
    bytes: Uint8Array;
};

type Multipart = {
    adminUploadsUploadMultipart: GeneratedMultipartAdapterFactory<UploadedPart>;
};

const multipart: Multipart = {
    adminUploadsUploadMultipart: ({ id, requiredParts }) => ({
        middleware: [existingUploadMiddleware],
        read: (request) => request.uploadedParts
    })
};

const handlers: GeneratedHandlers<{}, {}, Multipart> = {
    adminUploadsUploadMultipart: async (input) => {
        const file = input.body.required.file[0];
        const metadata = input.body.required.metadata[0];
        const repeatedCaptions = input.body.parts.get("caption") ?? [];
        return saveUpload(file, metadata, repeatedCaptions);
    }
};

registerGeneratedRoutes(app, handlers, undefined, { multipart });
```

Registration fails when a declared multipart operation has no adapter. On each request, generated policy middleware and context resolution run before adapter middleware; adapter `read` then runs before generated parameter and required-part validation. Missing required parts, and more parts than a declared maximum, become `GeneratedValidationError` input failures. Exceptions from application upload middleware or `read` remain application errors for the host error boundary to classify. Content-type rules, limits of single files, storage decisions, and richer part schemas belong in the adapter rather than the Swift API model.

Use a binary operation with MIME type `multipart/form-data` when the handler must receive the original multipart bytes instead. That route uses `Uint8Array` and preserves the exact boundary, content, and repeated-part representation; generated code does not reinterpret it as a named-part map. Choose structured multipart for typed uploaded values and raw multipart for byte-exact forwarding, verification, or legacy protocols.

### Express backend event streams

An event-stream operation generates a discriminated union named after the operation with an `Event` suffix, keyed by each event's mapped name. Events without data have no `data` field. Like a model, the union has an exported Zod codec: `<Operation>EventWireSchema`, a `z.discriminatedUnion("type", ...)` over `{ type, data? }` whose `data` uses the event data's wire schema, and `encode<Operation>Event`, which converts an event's data to its wire names and lossless scalar forms and parses the result with that schema. The handler returns an `AsyncIterable` of that union, directly or inside `generatedResponse(...)`, and receives an `AbortSignal` as its third argument:

```ts
const handlers: GeneratedHandlers = {
    showcaseEventStreamsGenerateReport: async (input, context, signal) => {
        const report = await reports.open(input.body); // a thrown error here is still a pre-stream error
        return (async function* () {
            for await (const row of report.rows(signal)) {
                yield { type: "rowReady", data: row };
            }
            yield { type: "completed", data: report.summary() };
        })();
    }
};
```

Until the handler returns, the operation behaves like any other: security failures, thrown and returned public errors, and status validation keep their existing responses. Then the route sends the success status, any `generatedResponse` headers, `Content-Type: text/event-stream`, `Cache-Control: no-cache` and `X-Accel-Buffering: no`, and writes each event as `event:` (the wire name), `id:` for resumable operations, and one `data:` line of JSON encoded by the event codec, with the same wire names and lossless numeric and scalar codecs as JSON responses. Data-less events get an empty `data:` line. Every event is validated before it is written; an invalid event or an error thrown by the iterable after the headers aborts the connection, after flushing the events already written, so clients see a transport error. The connection closes inside an unfinished chunk, because [some clients](#streams-that-are-cut-off) only report that. Errors at that point are not forwarded to the Express error boundary. The stream ends normally when the iterable completes.

A `: keep-alive` comment is written every 15 seconds; change the interval with `GeneratedRouteOptions.eventStreamKeepAliveIntervalMs`. When the client disconnects, or the stream aborts, the route aborts the handler's `AbortSignal` and calls `return()` on the iterator, which runs an async generator's `finally` blocks once its pending step settles; pass the signal to whatever the generator awaits so it stops promptly. The handler is not called for a client that left before it, such as during a session lookup. A client that leaves while the handler prepares the stream aborts the signal too, and `return()` is called on the iterator without reading an event.

Express also answers `HEAD` on the route of a `GET` operation. The handler runs, so the status and headers are those of the `GET`, but the response ends after the headers: the signal aborts and `return()` is called on the iterator without reading an event. Neither runs the body of an async generator, so release what the handler itself opened when the signal aborts.

Event data takes application schema bindings the way JSON response bodies take an `output` binding, one per event. An event-stream operation's entry in `GeneratedSchemaBindings` is a `GeneratedEventStreamBinding`: an optional `input` schema as for any operation, and an `events` object keyed by mapped name whose schemas receive the handler's value for that event's data and must transform it into the generated event data before the event codec validates and encodes it. `GeneratedHandlers<typeof bindings>` types each bound event's `data` as its schema's input. Event data whose type contains an unresolved external reference or a generic other than `PatchableValue` needs a binding, and registration fails without it. As in responses, each such reference is an `unknown` placeholder, so the data is typed `unknown` only when it is itself one. An `output` binding does not apply to event streams: it is a type error, and registration fails if one is supplied.

```ts
const bindings = {
    showcaseEventStreamsGenerateReport: {
        events: {
            rowReady: domainRowSchema.transform(toReportRow)
        }
    }
};

const handlers: GeneratedHandlers<typeof bindings> = {
    showcaseEventStreamsGenerateReport: async (input, context, signal) => (async function* () {
        for await (const row of reports.rows(input.body, signal)) {
            yield { type: "rowReady", data: row }; // a domain row, transformed by the binding
        }
    })()
};

registerGeneratedRoutes(app, handlers, bindings);
```

A binding that rejects an event's value after the headers aborts the connection like any other invalid event.

A resumable operation (`.eventStream(resumable: true)`) receives the `Last-Event-ID` request header as the optional `lastEventId` input field and yields `StreamMessage<Event>` values (`{ event, id? }`, exported from `runtime.ts`), so the handler chooses each event's `id:`.

### Express backend message channels

A message-channel operation generates two discriminated unions named after the operation with `ClientMessage` and `ServerMessage` suffixes, keyed by each message's mapped name, like event unions. `decode<Operation>ClientMessage` decodes a received `{ type, data? }` by wire name, and `<Operation>ServerMessageWireSchema` with `encode<Operation>ServerMessage` validate and encode a server message, with the same wire names and lossless numeric and scalar codecs as JSON bodies. The handler receives the incoming client messages as an `AsyncIterable` and an `AbortSignal`, and returns an `AsyncIterable` of server messages:

```ts
const handlers: GeneratedHandlers = {
    showcaseWebSocketsChat: async (input, context, incoming, signal) => {
        const room = await rooms.join(input.roomId, context); // a thrown error here is still an HTTP error
        return (async function* () {
            for await (const message of incoming) {
                if (message.type === "typing") yield { type: "memberTyping", data: { nickname: room.nickname } };
            }
        })();
    }
};
```

Express has no WebSocket support, so the generated runtime uses the `ws` package, which a standalone package with message channels lists as a dependency; add `ws` (and `@types/ws`) yourself in an existing project. Routes never own the HTTP server: call `attachGeneratedWebSockets(server, app)` from `runtime.ts` once after `listen()`. When the app has the routes of several generated backends, such as two API majors, the function of any of them serves the channels of all. A server takes one app: attaching it again changes nothing, and attaching another one throws. It hands each `upgrade` request to the Express app with a response bound to the socket, so the operation's security, context and parameter middleware run as for any route. Until the handler returns, errors keep their ordinary HTTP responses, written to the socket, which then closes; the same happens to an `upgrade` request that matches no channel route. A request that offers another upgrade, such as the `h2c` that Java's `HttpClient` offers, stays an ordinary request. A handshake reaches the channel whatever `GET` operations match its path, and every other request goes to those operations, each with its own policy. A `GET` on a channel's path that no operation serves gets `426 Upgrade Required`, `Connection: Upgrade` and `Upgrade: websocket`, without running the channel's policy. Returning the iterable completes the upgrade, so consume `incoming` inside it, never before returning. The handler is not called for a client that already left, and the signal aborts if the client leaves while the handler prepares the channel.

Browsers cannot set headers on a WebSocket, so before any middleware runs, `attachGeneratedWebSockets` copies each `roundtrip.header.<name>.<value>` subprotocol entry (both base64url-encoded without padding) into the request headers, unless the request carries the header itself or it is a [reserved header](#headers-in-subprotocol-entries). The handshake selects the `roundtrip` subprotocol whenever the client offers it and accepts clients that offer none.

#### Headers in subprotocol entries

Any page can offer any subprotocol entry, so every generated server ignores entries for headers that browsers or proxies set and servers trust: `Cookie`, `Origin`, `Referer`, `Host`, `Forwarded`, `X-Forwarded-*`, `X-Real-IP` and similar client address headers, `Via`, `Proxy-*`, `Sec-*` and connection headers. The full list is `ApiMessageChannel.reservedSubprotocolHeaders`. If your gateway adds other headers that the application trusts, such as `X-User-Id`, make it set them on every request, even when empty: a header the request carries always wins over an entry.

Each message is one JSON text frame, `{"type": "<wire name>", "data": ...}`. Undeclared types are skipped; a binary frame closes the channel with `1003`; a frame that is not a JSON object with a string `type`, or declared data that does not decode, closes it with `1007`. A received message larger than 1 MiB closes it with `1009`, and a 65th message waiting for the handler closes it with `1008`. The server pings every 15 seconds and terminates a connection that has not answered the previous ping. Change these limits with `GeneratedRouteOptions.messageChannels` (`maxMessageBytes`, `bufferSize`, `pingIntervalMs`). The returned iterable finishing closes the channel with `1000`; throwing, or yielding a message that fails validation, closes it with `1011`. However the channel closes, `incoming` ends (normally on `1000`, otherwise with a `GeneratedMessageChannelClosedError` carrying the code and reason), the handler's `AbortSignal` aborts, and the route calls `return()` on the iterator.

A message-channel operation's entry in `GeneratedSchemaBindings` is a `GeneratedMessageChannelBinding`, which takes an `input` schema only. Channel messages have no schema bindings, so generation rejects a channel message whose data contains an unresolved external reference or a generic other than `PatchableValue`.

## TypeScript Client Integration

Use `TypeScriptApiPackageGenerator` for a generated TypeScript package. Generated clients target TypeScript 7: the standalone package builds with `typescript` `^7.1.2`, and an existing project should compile the generated sources with TypeScript 7.

```swift
import TypeScriptApiGenerator

try TypeScriptApiPackageGenerator(
    package: typeScriptPackage,
    options: TypeScriptGeneratorOptions(
        packageName: "@example/api",
        packageVersion: "1.0.0",
        sourceDirectory: "src/generated",
        flavor: .tanStackQuery
    )
).write()
```

The plain flavor generates runtime, models, request builders, API interfaces, services, and package entry points. The TanStack Query flavor also generates query helpers and adds TanStack Query package metadata.

Relative operation paths are appended to `baseUrl`, including its own path: with `baseUrl: "https://example.com/api"`, `/items` is requested as `https://example.com/api/items`. The query of an absolute or runtime URL is sent unchanged, and query parameters are added after it.

Every query and mutation key starts with the operation's [API major](#api-majors), so the clients of two majors can share one `QueryClient`: `["v2", "CatalogProductsApi", "get_", request]`. The key of an unversioned operation has no major, and clients of several majors share its cached data. If your app uses several clients of the same API, such as one per server or account, pass your own key prefix to the helpers to keep their data apart:

```ts
const options = catalogProductsGetQueryOptions(api.catalogModule.productsApi, { productId: "p1" }, ["account", accountId]);
await queryClient.invalidateQueries({ queryKey: ["account", accountId] });
```

Every operation takes an `AbortSignal` as its optional second argument. Aborting it cancels the request, and the promise rejects with the signal's reason. The query helpers pass TanStack Query's signal, so it cancels the request of a query nobody observes any more. Mutations have no signal.

The package entry point re-exports every generated file, so each exported name must be unique across them. A model may share a name with a runtime export, such as a `Url` model's `decodeUrl`, and the entry point exports the model's. Any other shared name fails generation with `ambiguousExports`, for example a model named `AdminUsersGetRequest` next to the `get` operation of the `Users` service in the `Admin` module. Rename the model, or the module, service or operation. Generation also refuses two services or operations whose joined names are the same, such as `groupsList` of a `User` service and `list` of a `UserGroups` service.

Requests, responses, events and channel messages can have any type of the contract, also a single value, or a list or map of values. Dates are `Date`, URLs are `URL` and binary data in JSON is an `ArrayBuffer`, wherever they are, also in `PagedResults` and `LocalizedData`.

Models can have the names of built-in types, such as `Date`, `URL` or `Record`: `Models.Date` is the model, and generated files write `globalThis.Date` where the model hides the built-in type. A property or parameter named like a Swift keyword, such as `class`, `default` or `in`, keeps that name. The variants of a dynamic object have the members `objectType` and `payload`, so an extra property with one of these names becomes `objectType_` or `payload_`. Express servers follow the same rules.

Event-stream operations return `Promise<AsyncIterable<Event>>`, where `Event` is a discriminated union named like the operation's request type with `Event` in place of `Request` (for example `ShowcaseEventStreamsGenerateReportEvent`), such as `{ type: "rowReady"; data: Models.ReportRow } | { type: "heartbeat" }`. The `type` is the event's mapped name, and data is decoded with the generated model decoders. The promise resolves once success headers arrive, and a non-success status rejects it with `ApiError`. Pass an `AbortSignal` as the second argument; aborting it, leaving the `for await` loop early or calling `return()` on the iterator, even before the first event, closes the connection. Undeclared event names are skipped, a declared event whose data fails to decode ends iteration with an error, and a dropped connection fails iteration.

Event data and dynamic objects are checked more strictly than other responses, whose decoders stay lenient. Before decoding an event, the client checks the parsed JSON against the event's data schema: required properties must be present and non-null, optional properties may be absent (and `null` only when nullable), and every value must have the JSON kind of its schema, recursing into nested objects, arrays and maps. Strings, enums with string values, dates, UUIDs, URLs and base64 binary must be JSON strings; integers (including 64-bit ones, which the client represents as `number`), doubles and enums with integer values must be JSON numbers. Unknown properties are accepted, so servers can add fields without breaking clients, and a dynamic object with an unknown discriminator is left to its decoder (its garbage case, or an error). Malformed JSON ends iteration with a `SyntaxError`; data that does not match its schema ends it with a `TypeError` naming the event and the offending path, such as `row_ready.value is missing`. The decoder of a dynamic object makes the same check in any response and throws the same `TypeError`. Only types used as event data or in dynamic objects get generated `check…` functions.

```ts
const api = new ApiModules(new ApiClient({ baseUrl: "https://api.example.com", apiKey: token }));
const controller = new AbortController();
const events = await api.showcaseModule.eventStreamsApi.generateReport({ body: { query: "sales" } }, controller.signal);
for await (const event of events) {
    switch (event.type) {
        case "rowReady":
            console.log(event.data.value);
            break;
        case "completed":
            console.log(event.data.rowCount);
            break;
    }
}
```

Resumable operations yield `StreamMessage<Event>` values with the event and its last event ID (`id`, carried forward between events), and accept an optional `lastEventId` request property sent as `Last-Event-ID`. The client never reconnects on its own and ignores `retry:`; reopening the stream belongs to the application. TanStack Query helpers are not generated for event-stream operations.

Event streams require `fetch` response streaming (a readable `Response.body`). Browsers and Node.js support it; some runtimes, such as React Native, do not, and the call rejects with `ApiError` there.

Message-channel operations return `Promise<MessageChannel<ClientMessage, ServerMessage>>`. The two discriminated unions are named like the operation's request type with `ClientMessage` and `ServerMessage` in place of `Request`, keyed by mapped name like event unions, and go through the same model encoders and decoders as request and response bodies. The client uses the global `WebSocket`, so a runtime without one is unsupported. It builds a `ws:` or `wss:` URL from the base URL, path and query parameters. Browsers cannot set headers on a WebSocket, so the client offers the subprotocol `roundtrip` followed by one `roundtrip.header.<name>.<value>` entry per header, both base64url-encoded without padding: default headers, `Authorization` on secured operations and each header parameter that has a value. The promise resolves once the server accepts the handshake. A refused handshake rejects it with `ApiError.connectionFailed()`, because browsers do not expose the handshake status.

```ts
const channel = await api.showcaseModule.webSocketsApi.chat({ roomId: "lobby", nickname: "ada" }, controller.signal);
channel.send({ type: "say", data: { requestId: "r1", text: "hello" } });
for await (const message of channel) {
    if (message.type === "message") console.log(message.data.text);
}
```

`send(message)` sends a client message; sends go out in the order they were made, and sending after the channel closed throws `ApiError`. `close()`, aborting the signal or leaving the `for await` loop early closes the channel with `1000`. Iteration skips undeclared server message types, ends normally when the channel closes with `1000`, and otherwise fails with a `MessageChannelClosedError` carrying the close code and reason. Server message data is checked like event data. A binary message, a message that is not a JSON object with a string `type`, data that does not decode, a message larger than 1 MiB and a 65th message waiting for iteration fail it with `1003`, `1007`, `1007`, `1009` and `1008` respectively. The standard `WebSocket` cannot send those codes, so the client then closes the connection without a code and the server sees `1005`. Change the limits with `ApiClientOptions.messageChannels` (`maxMessageBytes`, `bufferSize`). The client answers pings, never pings on its own, has no idle timeout and never reconnects. TanStack Query helpers are not generated for message channels.

Common integration flow:

```sh
npm install --prefix generated/typescript
npm run --prefix generated/typescript build
```

Then consume the generated package by workspace link, package manager workspace, or published package.

## Redirects to Another Origin

Generated clients follow redirects by the rules of their HTTP library, but drop your app's headers when a redirect leads to another origin. The origin is the scheme, host and port of a URL, so another port is another origin.

- A redirect on the same origin sends the request again with all its headers.
- A redirect to another origin drops the headers of the operation, the default headers, `Authorization` and `Cookie`. Only `Accept`, `Accept-Language`, `Accept-Encoding`, `Content-Type`, `Content-Length`, `Content-Encoding`, `Content-Language` and `User-Agent` stay, next to the headers that the HTTP library writes itself, such as `Host`. The dropped headers stay dropped for the rest of the chain, even when it returns to the first origin.
- The method and body follow the rules of the HTTP library. A `307` to another origin, for example, sends the body there.

The rule covers calls, uploads, event streams, and message channels where the library follows a redirect of their handshake. If the other server needs credentials, call it through an operation with a `.runtime` path.

- **Swift**: roundtrip-swift applies the rule since version 3.0.0.
- **Android**: the `followRedirects` and `followSslRedirects` settings of your `OkHttpClient` apply. Headers that your interceptors add are dropped too. Your cookie jar, authenticator and network interceptors still see every request and decide for themselves what the new host gets. Message channels follow redirects by the same rule.
- **Kotlin Multiplatform**: the `followRedirects` setting and the `HttpRedirect` plugin of your `HttpClient` apply; Ktor only follows redirects of `GET` and `HEAD` by default. Headers that your plugins and interceptors add are dropped too, except cookies that the storage of `HttpCookies` has for the new host. A redirected message channel opens with the CIO engine, and fails with the OkHttp, Darwin and Java engines. If you let an engine follow redirects itself in its own configuration, its rules apply instead.
- **TypeScript**: the client follows redirects itself in Node.js, Deno and Bun. Browsers hide redirects from scripts, so the browser follows them there, and sends your headers to another origin only when that origin allows them through CORS. React Native also follows redirects itself, by its own rules. Message channels do not follow redirects.

## Vapor Server Integration

Use `SwiftVaporApiPackageGenerator` when the generated output owns a Vapor project or generated Vapor files inside one.

```swift
import SwiftVaporGenerator

try SwiftVaporApiPackageGenerator(
    package: vaporPackage,
    options: SwiftVaporGeneratorOptions(
        appName: "ExampleApi",
        moduleName: "App",
        generatePackage: true,
        generateRunTarget: true,
        generateDockerfile: true
    )
).write()
```

Defaults generate a Swift package with a Vapor dependency, `App` target, `Run` executable, generated controllers, request models, service protocols, runtime support, route registration, and Dockerfile.

For an existing Vapor project, start with `SwiftVaporGeneratorOptions.existingProject(moduleName: "App")`. It omits all application scaffolding, including `configure.swift`. The older individual flags remain available for partial standalone scaffolding:

- Set `targetDirUrl` to the Vapor project root only if generated project files are acceptable there.
- Use `generatePackage: false`, `generateRunTarget: false`, or `generateDockerfile: false` when those files are hand-owned.
- Keep hand-written service implementations separate from generated service protocols and controllers.
- Register generated routes from the generated route configuration file in your app setup.

Vapor needs one name for a path parameter that several routes of the same method share. When operations name it differently, such as `GET /users/{id}` and `GET /users/{user_id}/posts`, their routes use the name of the operation declared first. Only code that calls `req.parameters.get(_:)` itself sees this name; the request types keep the names of the contract.

Vapor's router does not go back to a parameter once a fixed segment matched, so `GET /users/me` would hide `GET /users/{id}/posts` from `/users/me/posts`. The generated controller registers that path for the second operation too, whose `id` is then `me`. When a request matches several operations, the one with the first fixed segment from the left runs, as in Express. The generator only knows the routes of the contract: a route that you register yourself, such as `/users/settings`, still hides `/users/settings/posts`.

### Vapor security

Routes of `.secured` operations call `requireAuthorization` on your `GeneratedSecurityMiddleware` before the service, and routes of `.optional` operations call `authorizeOptional`. Throw `Abort(.unauthorized)` to reject a request. As soon as the package has such an operation, the generated `routes` functions require a `security` argument and the scaffolded `configure` throws `MissingSecurityMiddlewareError` at startup without one:

```swift
struct TokenSecurity: GeneratedSecurityMiddleware {
    func requireAuthorization(_ request: GeneratedSecurityRequest) async throws { /* verify request.headers */ }
    func authorizeOptional(_ request: GeneratedSecurityRequest) async throws { /* verify a token when there is one */ }
}

try routes(app, services: services, security: TokenSecurity())
```

`AllowAllGeneratedSecurityMiddleware()` accepts every request. Pass it explicitly only when something in front of the application already authenticates requests, or in tests.

Security and the service read headers and cookies from the same `GeneratedRequestHeaders`, so the value your middleware checks is the value the service receives:

- `request.headers["Authorization"]` finds a header whatever the case of its name.
- A request that repeats `Authorization` gets a `400` before the middleware runs.
- The values of any other repeated header are joined with a comma, in the order they were sent.
- `request.cookies["session"]` is percent-decoded once and has no surrounding quotes. A value that is not valid percent-encoding is passed on unchanged. The first of several cookies with the same name wins.

An unsecured operation without header or cookie parameters ignores both.

### Vapor request bodies

Bodies have a [size limit](#request-body-limits). The body is read before your security middleware runs, but `GeneratedSecurityRequest` does not contain it. To check a signature over the body, put a Vapor middleware on the routes. It runs before the body is read, so it calls `try await request.body.collect(max:).get()` itself, with a limit that fits. The generated route then uses the collected body.

JSON operations accept `application/json` and media types ending in `+json`, such as `application/merge-patch+json`, and answer `415` to anything else. The body is always decoded with the JSON decoder registered in Vapor's `ContentConfiguration`, whatever the request's `Content-Type`. Dates with a fraction are read even if that decoder uses `.iso8601`, and a date that does not exist or has another form than `2026-12-24T10:20:40Z` or `2026-12-24T10:20:40.123+02:00` gets a `400`, as it does in parameters. Multipart operations answer `400` to a request without a boundary and to a body without its closing boundary, such as an upload cut off in transit. A form without parts is valid and leaves every part absent.

### Vapor event streams

An event-stream operation generates one `Sendable` event enum per operation, named after its request type with an `Event` suffix (for example `ShowcaseEventStreamsGenerateReportOperationEvent`). Events with data carry it as an associated value; data-less events are plain cases. The service method returns the events as an `AsyncThrowingStream`:

```swift
func generateReport(_ request: ShowcaseEventStreamsGenerateReportOperationRequest) async throws
    -> GeneratedResponse<AsyncThrowingStream<ShowcaseEventStreamsGenerateReportOperationEvent, any Error>>
```

Resumable operations return `AsyncThrowingStream<StreamMessage<Event>, any Error>`, so the handler can set each event's `id`, and their request carries `lastEventId` from the `Last-Event-ID` header.

The generated route writes every event as a server-sent event with `Content-Type: text/event-stream`, `Cache-Control: no-cache` and `X-Accel-Buffering: no`, and sends a `: keep-alive` comment every 15 seconds. Change the interval at runtime:

```swift
app.generatedEventStreams = GeneratedEventStreamConfiguration(keepAliveInterval: 5)
```

Errors thrown before the service returns, security failures and unexpected statuses keep their usual responses. After that, an event that fails JSON encoding or an error thrown by the sequence aborts the connection. The Swift client on Apple platforms [does not see that](#streams-that-are-cut-off), so end a finite stream with an event of its own. When the client disconnects, the next write fails and the sequence is cancelled; with an idle stream that happens at the next keep-alive.

### Vapor message channels

A message-channel operation generates two `Sendable` enums per operation, named after its request type with `ClientMessage` and `ServerMessage` suffixes (for example `ShowcaseWebSocketsChatOperationClientMessage`). Messages with data carry it as an associated value; data-less messages are plain cases. The service method receives the client messages and returns the server messages:

```swift
func chat(
    _ request: ShowcaseWebSocketsChatOperationRequest,
    messages: AsyncThrowingStream<ShowcaseWebSocketsChatOperationClientMessage, any Error>
) async throws -> AsyncThrowingStream<ShowcaseWebSocketsChatOperationServerMessage, any Error>
```

Consume `messages` from inside the sequence you return, never before returning: the generated route upgrades the request only once the method returns. Until then, the operation behaves like any other: security failures, parameter errors and errors the method throws keep their usual HTTP responses. A `GET` without `Upgrade: websocket` gets `426 Upgrade Required` and never reaches the service. The route reads headers carried as `roundtrip.header.<name>.<value>` subprotocol entries into the request before security and parameters run, unless the request carries the header itself or it is a [reserved header](#headers-in-subprotocol-entries), and selects the `roundtrip` subprotocol whenever a client offers it. It does not check `Origin`.

Every message is a JSON text frame, `{"type": "<wire name>", "data": <data>}`. The route skips client messages whose type the channel does not declare, and closes the channel with:

- `1000` when the returned sequence finishes;
- `1003` on a binary frame;
- `1007` on a frame that is not a JSON object with a string `type`, or declared data that does not decode;
- `1008` when more client messages wait than the incoming buffer holds;
- `1009` on a client message larger than the size limit;
- `1011` when the returned sequence throws or a server message fails JSON encoding.

`messages` ends normally when the channel closes with `1000`, and throws `GeneratedMessageChannelClosed`, which carries the close code, otherwise (`1006` when the client disconnects without a close frame). The client closing or disconnecting also cancels the returned sequence, after `messages` has ended, so a service that stops reading when it is cancelled still sees the close code. The server pings every 15 seconds and terminates a channel that has not answered the previous ping. Change the ping interval, the size limit (1 MiB) and the incoming buffer (64 messages) at runtime:

```swift
app.generatedMessageChannels = GeneratedMessageChannelConfiguration(pingInterval: 30, maxMessageSize: 64 * 1024, incomingBufferSize: 16)
```

Vapor's frame limit rejects a single frame over the size limit before buffering it. A message split into several frames is only checked once it has been reassembled, because Vapor's WebSocket upgrade does not expose the frame aggregator's limits.

## Kotlin Spring Boot Server Integration

Use `KotlinSpringBootApiPackageGenerator` to generate Spring Boot server skeletons.

```swift
import KotlinSpringBootGenerator

try KotlinSpringBootApiPackageGenerator(
    package: springPackage,
    options: KotlinSpringBootGeneratorOptions(
        basePackage: "com.example.api",
        applicationName: "ExampleApiApplication",
        gradle: KotlinSpringBootGradleOptions(
            projectName: "example-api",
            group: "com.example",
            version: "1.0.0"
        ),
        generateApplication: true,
        generateRuntime: true
    )
).write()
```

Generated output includes Gradle files, controllers, request DTOs, model DTOs, service interfaces, runtime support, and optionally the application entry point.

The generated project targets Spring Boot 4.2.1, Kotlin 2.4.21 (the version its BOM manages), and a JDK 25 toolchain. It imports the Spring Boot BOM with Gradle's native `platform(...)` support rather than the `io.spring.dependency-management` plugin, so the BOM does not change the Kotlin compiler version that ktlint runs on.

For an existing Spring Boot service, start with `KotlinSpringBootGeneratorOptions.existingProject(basePackage: "com.example.api")`:

- Generate into a module or source root that is clearly owned by the generator.
- Set `generateApplication: false` when your app already has its own `@SpringBootApplication`.
- Implement generated service interfaces in hand-written code outside generated paths, as Spring beans. Until you do, a generated `NotImplemented…` `@Fallback` bean answers that service's operations with `501`.
- Keep package names stable; generated imports are derived from `basePackage`.
- Use JDK 25, as generated projects do. Event streams and message channels need virtual threads, which do not compile before JDK 21 and can still hold a platform thread while a send blocks before JDK 24.
- Let path parameters contain slashes, as described [below](#slashes-in-spring-boot-path-parameters), and queries [brackets](#brackets-in-spring-boot-queries).

### Slashes in Spring Boot path parameters

Clients send a `/` or `\` inside a path parameter as `%2F` or `%5C`. Tomcat answers such a request with its own `400` page unless its connector lets them through. The generated application entry point configures that. An application with its own entry point has to do it itself, or operations and message channels never receive those values:

```kotlin
@Configuration
class EncodedSlashes {
    @Bean
    fun encodedSlashesInPaths() =
        TomcatConnectorCustomizer { connector ->
            connector.encodedSolidusHandling = EncodedSolidusHandling.PASS_THROUGH.value
            connector.encodedReverseSolidusHandling = EncodedSolidusHandling.PASS_THROUGH.value
        }
}
```

`TomcatConnectorCustomizer` is in `org.springframework.boot.tomcat`, and `EncodedSolidusHandling` in `org.apache.tomcat.util.buf`. Use `PASS_THROUGH` rather than `DECODE`, so that an encoded slash never separates path segments. The setting applies to every path of the application.

Spring Security's firewall also refuses these requests by default. If you use it, declare a `StrictHttpFirewall` bean with `setAllowUrlEncodedSlash(true)` and `setAllowBackSlash(true)`. A proxy in front of the application must forward the path without decoding it.

### Brackets in Spring Boot queries

Many clients send the brackets of a query such as `?filter[name]=a` without encoding them, and Tomcat answers such a request with its own `400` page. The generated `main` lets them through. An application with a `main` of its own does it with one of Spring Boot's properties:

```properties
server.tomcat.relaxed-query-chars=[,]
```

The value is a list with a comma between the characters. If you set the property for other characters, keep the brackets in it, because your value replaces the generated one.

### Spring Boot JSON bodies

Controllers read and write the bodies of `.json` operations with kotlinx.serialization themselves, not through Spring's message converters. So a whole body of any type, such as a string, binary data, or a list of dates, has the same JSON as a model property of that type, whatever converters the application configures.

- A malformed body answers `400`. It throws Spring's `HttpMessageNotReadableException`, which your own `@ExceptionHandler` can handle. An exception of the service keeps its usual response, `500` unless you map it.
- A type you map with `KotlinSpringBootTypeMapping` needs a kotlinx serializer when an operation uses it as a body, as it already does inside a model.
- `GeneratedSerializationConfiguration` registers a converter for generated models. Generated controllers do not use it; it lets your own controllers read and return those models.

### Spring Boot security

Controllers call `requireAuthorization` on your `GeneratedSecurityMiddleware` bean for `.secured` operations and `authorizeOptional` for `.optional` ones, before the service. Throw a `ResponseStatusException(HttpStatus.UNAUTHORIZED)` to reject a request. As soon as the package has such an operation, the application does not start until you declare that bean:

```kotlin
@Component
class TokenSecurity : GeneratedSecurityMiddleware {
    override suspend fun requireAuthorization(request: GeneratedSecurityRequest) { /* verify request.request.getHeader("Authorization") */ }

    override suspend fun authorizeOptional(request: GeneratedSecurityRequest) { /* verify a token when there is one */ }
}
```

Without an `Authorization` header, your middleware chooses the response. If it accepts the request anyway, the controller answers `400`, because the service request needs the header.

The generated `GeneratedSecurityInterceptor` runs the middleware before Spring binds the parameters and body, so a client without valid credentials cannot tell a malformed request from a valid one. It blocks the request thread until the middleware returns. Component scanning registers it. An application that does not have it, such as one that imports the controllers one by one, is still protected: the controller then runs the middleware itself, after binding.

Two answers still come before the middleware. A request that matches no route gets Spring's `404`, `405`, `406` or `415`. A multipart body is parsed first, unless you set `spring.servlet.multipart.resolve-lazily=true`, which also avoids storing the uploads of rejected requests.

`AllowAllGeneratedSecurityMiddleware` accepts every request. Declare it as a bean yourself only when something in front of the application, such as Spring Security, already authenticates requests, or in tests.

### Spring Boot event streams

Each event-stream operation generates a `@Serializable` sealed interface named after the operation with an `Event` suffix. Events with data are data classes with a `data` property, data-less events are data objects, and each `@SerialName` is the event's wire name. The service returns a `Flow` of those events, and the generated controller streams it through an `SseEmitter` on Spring MVC:

```kotlin
override suspend fun generateReport(request: ShowcaseEventStreamsGenerateReportRequest) =
    GeneratedResponse(flowOf(ShowcaseEventStreamsGenerateReportEvent.Progress(ReportProgress(50.0))))
```

Resumable operations return `Flow<StreamMessage<Event>>`, so the service sets each event's `id`, and their request carries the client's `Last-Event-ID` as `lastEventId`.

- Errors thrown by the suspending service function, security failures and unexpected statuses happen before the stream starts and keep their usual responses. Errors thrown by the `Flow`, a timeout inside it (`withTimeout`) included, and events that fail to encode, abort the connection. The Swift client on Apple platforms [does not see that](#streams-that-are-cut-off), so end a finite stream with an event of its own.
- Streams never hit `spring.mvc.async.request-timeout`: the emitter has no timeout. A `: keep-alive` comment is written every `generated.event-streams.keep-alive-interval` (default `15s`, any Spring `Duration` value).
- A client disconnect is detected on the next write, at the latest at the next keep-alive, and cancels the collection of the `Flow`.
- A client that stops reading holds up only its own stream, because each stream is collected on its own virtual thread. A write that makes no progress within the web server's limit ends the connection and cancels the collection of the `Flow`. On Tomcat, the limit is `server.tomcat.connection-timeout` (default `60s`), which also limits how long Tomcat waits for request data.
- Open streams end when the application stops, so graceful shutdown does not wait for them. So do streams that open while it stops.
- Generation rejects an event whose class would have the name of its event interface.

### Spring Boot message channels

Each message-channel operation generates two `@Serializable` sealed interfaces named after the operation with `ClientMessage` and `ServerMessage` suffixes, in the shape of stream events: data classes with a `data` property, data objects for data-less messages, and `@SerialName` set to the wire name. The service receives the request and the incoming client messages, and returns a `Flow` of server messages:

```kotlin
override suspend fun chat(
    request: ShowcaseWebSocketsChatRequest,
    incoming: Flow<ShowcaseWebSocketsChatClientMessage>,
): Flow<ShowcaseWebSocketsChatServerMessage> =
    incoming.map { ShowcaseWebSocketsChatServerMessage.MemberTyping(ChatMember(request.nickname ?: "anonymous")) }
```

The generated controller registers each channel with spring-websocket, staying on Spring MVC without STOMP or WebFlux, and a package with channels adds `spring-boot-starter-websocket` to its Gradle build. Projects generated with `existingProject` add that dependency themselves.

- A WebSocket handshake reaches the channel whatever other operations match its path. A `GET` that is not a handshake gets `426 Upgrade Required`, unless a `GET` operation has the same path and serves it.
- Security, parameter parsing and the service function run before the upgrade, so their errors keep their usual HTTP responses, including those of the application's `@RestControllerAdvice`. Consume `incoming` inside the returned `Flow`, never before returning: the upgrade happens only once the function returns.
- Header parameters and `Authorization` fall back to the `roundtrip.header.<name>.<value>` subprotocol entries that browsers send, and a header the request really carries wins. [Reserved headers](#headers-in-subprotocol-entries) are ignored. The server selects the `roundtrip` subprotocol when offered. Channels accept handshakes from any origin, because credentials travel in headers rather than cookies.
- The `Flow` completing closes the channel with `1000`, and an exception, a timeout inside the `Flow` (`withTimeout`) included, or a server message that fails to encode, closes it with `1011`. A client close or disconnect completes `incoming` and cancels the collection of the `Flow`. When the application stops, channels that are open or opening close with `1001`. The application waits for that before it stops the web server, but no longer than 5 seconds. Handshakes that arrive in the meantime get a `503` response.
- Received messages of undeclared types are skipped. A binary message closes with `1003`, and a malformed message or undecodable data closes with `1007`.
- A received message is limited to `generated.message-channels.max-message-size` (default `1MB`, any Spring `DataSize`), measured in UTF-8 bytes, and closes with `1009` beyond. Up to `generated.message-channels.incoming-buffer-size` received messages (default `64`) wait for the service to consume them, and a full buffer closes with `1008`. A service may stop collecting `incoming` while its `Flow` keeps sending: the channel stays open and drops the messages that follow.
- The server pings every `generated.message-channels.ping-interval` (default `15s`) and closes with `1001` a connection that has not answered the previous ping.
- A client that stops reading holds up only its own channel, because each channel runs on its own virtual threads. A message that cannot be sent within `generated.message-channels.send-timeout` (default `20s`) ends the connection and cancels the collection of the `Flow`. The setting applies to Tomcat; other web servers use their own limit.

## Request Body Limits

Every generated server reads a request body into memory. Most bodies have a limit, and a larger one gets a `413`:

| Server | JSON | Binary and file | Multipart |
| --- | --- | --- | --- |
| Vapor | 1 MB | 20 MB | 20 MB |
| Express | 1 MB | 20 MB | 20 MB |
| Spring Boot | none | none | 20 MB for a file and for the whole request |

Set the limits in your own code or configuration, not in generated files.

**Vapor.** Set `generatedBodyLimits` in `configure`. It applies to the generated routes only. They ignore Vapor's `app.routes.defaultMaxBodySize`, which keeps limiting the application's own routes:

```swift
app.generatedBodyLimits = GeneratedBodyLimits(json: "2mb", upload: "50mb")
```

**Express.** Pass `bodyLimits`, in bytes, to `registerGeneratedRoutes`. They apply to the default parsers: a `jsonBodyParser` or `rawBodyParser` of your own has its own limit. A multipart route refuses a request whose `Content-Length` is over the limit, and hands the limit to your adapter as `maxBodySize`, to apply to requests without a `Content-Length`. The refusal reaches your error boundary as an error with `status: 413`, also when your `mapError` returns `undefined` for it:

```ts
registerGeneratedRoutes(app, handlers, undefined, { bodyLimits: { json: 2 * 1024 * 1024, upload: 50 * 1024 * 1024 } });
```

**Spring Boot.** The generated `main` raises Spring's multipart limits, which are 1 MB for a file and 10 MB for a request. An application with a `main` of its own keeps Spring's. Configure either with Spring's own properties:

```properties
spring.servlet.multipart.max-file-size=50MB
spring.servlet.multipart.max-request-size=50MB
```

Neither Spring nor Tomcat limits other bodies. Limit those in the proxy in front of the server.

## OpenAPI Documentation Integration

Use `OpenApiYamlPackageGenerator` for contract documentation and external tooling.

```swift
import OpenApiYamlGenerator

try OpenApiYamlPackageGenerator(
    package: openApiPackage,
    options: OpenApiYamlGeneratorOptions(
        title: "Example API",
        version: "1.0.0",
        servers: [
            "https://api.example.com"
        ],
        fileName: "openapi.yaml"
    )
).write()
```

Generated documents declare `openapi: 3.2.0`. An event-stream operation documents `text/event-stream` content for each acceptable status, with an `itemSchema` that is a `oneOf` over its stream events: each event constrains `event` to its wire name and, when it carries data, documents `data` as a JSON string (`contentMediaType: application/json`) whose `contentSchema` references the event's schema. Resumable operations also document the event `id` and an optional `Last-Event-ID` request header. Public errors keep their JSON responses. An array query or cookie parameter is documented with `style: form` and `explode: false`, the single comma-separated value (`?status=active,paused`) that every generated client sends and every generated server reads.

Every declared type is one component named after it, whichever module declares it. Component names only allow ASCII letters, digits, `.`, `-` and `_`, so `Café` is the component `Cafe`, and a letter without an ASCII base becomes its code point, such as `U65E5`. Two different types that would be the same component fail validation with an error that names both; rename one of them. That includes a model named like a component the generator makes, such as `PagedResultsUser`. Declaring the same schema twice is fine.

An `operationId` is the names of the module, service and operation, such as `ShopOrdersList`. Only where two operations would have the same one, both separate the names with `_`: `Shop_Order_ItemList` and `Shop_OrderItem_List`. Each message of a message channel is a component named after the channel, the direction and the message's property name.

A secured operation refers to the `apiKey` security scheme, which describes the `Authorization` header. The header is not listed as a parameter.

OpenAPI does not allow two paths that only name their placeholders differently. Operations such as `GET /users/{id}` and `DELETE /users/{user_id}` are therefore documented under one path, with the placeholder names of the operation declared first.

Schemas describe the JSON that the generated servers send and accept:

- `PagedResults` is an object with `results`, `next` and `count`, and `LocalizedData` one with `values`. Each use is a component named after its content, such as `PagedResultsUser` or `LocalizedDataString`.
- Integers have their format, such as `uint32`, and those below 64 bits their `minimum` and `maximum`.
- An initial value is the `default` of the property that has it. That of an enum is the value in JSON, not the case name. The body of a `PATCH` has no defaults, because a field left out stays as it is.
- Each variant of a dynamic object is a component of its own, named after the object, the variant and `Variant`, such as `NotificationEnvelopeEmailVariant`. The object is a `oneOf` over them, with a `discriminator` that maps each value to its variant. A variant merged into its object with `objectDataPropertyName: "__self__"` is an `allOf` of its payload and the object's own properties.

### Internal operations and modules

Append `.internal()` to an operation, or to an `ApiModule` to mark every operation in it, to keep it out of the OpenAPI document. Use it for operations your own apps call with no compatibility guarantee, or for test-only probes. Every server and client target still generates internal operations. The OpenAPI document leaves them out of `paths`, and leaves out of `components` the schemas only internal operations use and every schema an internal module declares. A schema that a public operation also uses stays. `.internal()` and `.backendOnly()` are independent: an operation marked with both is served, left out of clients, and left out of the document.

```swift
ApiModule(name: "Probes", definitions: [
    ApiService(name: "Health", operations: [.get(name: "probe", path: .relative("/probe"))])
]).internal()

ApiOperation.get(name: "syncState", path: .relative("/sync"), response: syncState.asRef).internal()
```

The OpenAPI target fails validation when the document would describe a type declared only by an internal module: a public operation, or a public model the document keeps, refers to it directly or through other models, with its schema or only by name. The error names the operation or model, the type and the module. Move the type out of the internal module, or mark the operation internal.

The sample validates and renders OpenAPI docs with Redocly:

```sh
redocly lint --extends spec generated/openapi/openapi.yaml
redocly build-docs generated/openapi/openapi.yaml --output generated/openapi/index.html
```

## Regeneration Workflow

Recommended CI order:

```sh
swift run --package-path api-generator ApiGenerator
swift test --package-path GeneratedApi
npm run --prefix generated/typescript build
./gradlew -p generated/kotlin build
./gradlew -p generated/spring build
swift build --package-path generated/swift-vapor
redocly lint --extends spec generated/openapi/openapi.yaml
```

Use commands that match targets you generate. Keep them close to your normal app build so stale generated output is caught quickly.

## Repository Sample

Run included sample generator:

```sh
./samples/generate.sh
```

This builds `samples/cli`, runs it, and writes generated source files under:

- `samples/swift-client/src/generated`: Swift client, generated from the v2 contract.
- `samples/swift-client/src-v1/generated`: the catalog's v1 Swift client, used next to the v2 client.
- `samples/swift-client/src-uploads/generated`: uploads with every method and response, `samples/cli/src/Uploads.swift`, that only the tests of the Swift client use.
- `samples/swift-client-tests`: hand-written HTTP and WebSocket tests of the Swift client sample (not generated).
- `samples/kotlin`: Kotlin Multiplatform client project, with the catalog's v1 client in `com.example.apiv1`.
- `samples/kotlin-app`: a hand-written app module whose only dependency is the project in `samples/kotlin`. It compiles when that project passes on the libraries of its public API (not generated).
- `samples/android`: native Android client library and HTTP/content-URI integration tests, with the catalog's v1 client in `com.example.apiv1`.
- `samples/spring`: Kotlin Spring Boot server project. Its `com.example.wire` package, which the two Kotlin client samples have as well, is a second contract, `samples/cli/src/Wire.swift`, that only the tests use: they send every kind of body and parameter value and compare the raw HTTP exchange.
- `samples/typescript`: TypeScript client package, with the catalog's v1 client in `src/generated/v1`.
- `samples/typescript-e2e`: a hand-written test in which the TypeScript client sample talks to the Express backend sample: it patches a user, sends parameters and uses the showcase message channel (not generated). It imports both builds, so neither package depends on the other.
- `samples/parameter-cases.json`: requests and the [parameter values](#parameter-values-on-the-wire) read from them (not generated). The tests of the Vapor, Spring Boot and Express samples all run it.
- `samples/agreement-cases.json`: bodies with [fixed boolean values](#rest-resource-shorthand) and the status that every server answers (not generated). The tests of the Vapor, Spring Boot and Express samples all run it.
- `samples/path-cases.json`: the request of each operation with special characters in its [path](#text-in-relative-paths) (not generated). The tests of every sample server and client run it.
- `samples/openapi/v1`, `samples/openapi/v2`: OpenAPI YAML and generated HTML docs, one per major.
- `samples/openapi/backend`: the OpenAPI YAML of the Express backend sample.
- `samples/openapi-tests`: a hand-written test that sends requests to the Express backend sample and validates its traffic against `samples/openapi/backend` (not generated).
- `samples/swift-vapor`: Vapor server project.
- `samples/swift-vapor-tests`: hand-written HTTP and WebSocket tests of the Vapor sample's event streams and message channels (not generated).

The sample includes conventional REST resources, a `Catalog` module whose product changed incompatibly in v2 while v1 keeps being served next to an unversioned `Meta` module, plus `Showcase` and `Tenant` modules that exercise manual operations, nested resources, sub-operations, custom parameters, binary/file transports, dynamic objects, enums, dictionaries, external references, and generated API module aggregation.

## Migration Notes

### A fixed path segment hides no other operation in Vapor

With `GET /users/me` and `GET /users/{id}/posts`, a Vapor server answered `404` to `/users/me/posts`. It now runs the second operation with `me` as the `id`, as Express and Spring Boot do. Generated controllers register [additional routes](#vapor-server-integration) for this.

### Spring Boot accepts brackets in a query

Tomcat answered `400` to a query with brackets that are not percent-encoded, such as `?filter[name]=a`, before the request reached the generated controller. The generated `main` now allows them, as Vapor and Express do. An application with a `main` of its own has to [set a property](#brackets-in-spring-boot-queries).

### Vapor and Spring Boot check fixed boolean values in every body

A `.boolLiteral` property only takes its fixed value, but Vapor and Spring Boot checked this for `PATCH` bodies only. In other bodies the wrong value reached the service. They now answer `400`, as Express does, also when the model is in a list, in another model or in a dynamic object. An optional property may still be absent or `null`.

In Spring Boot, the constructor of the generated class makes the check, so your service can no longer create such a model with the wrong value either: it throws an `IllegalArgumentException`. In Vapor, the check is part of decoding.

### A `GET` with a request body is refused

Only the Android generator refused a `GET` operation with a request body. The Swift and TypeScript clients compiled, but `URLSession` and `fetch` failed every call. `validateContract()`, and with it every generator, now refuses the operation and names it. Use another method, such as `POST`, or send the values as query parameters. This also applies to backend-only operations.

### A `.uint` is a `ULong` in Kotlin

The Kotlin Multiplatform, Android and Spring Boot targets used to generate `UInt`, which has 32 bits, for `.uint` and `.uintArray`. Every other target uses 64 bits, so the clients could not read `5000000000`, and Spring Boot answered it with `400`. They now generate `ULong` in models, parameters, lists, maps, events, messages and defaults. The JSON does not change.

This changes the types in your Kotlin code. After regenerating, write `5uL` or `count.toULong()` where the compiler expects a `ULong`. To keep `UInt`, declare the value as `.uint32` in the contract; the servers then refuse larger values.

### Kotlin targets accept models named like a generic type of the runtime

A model can now have the name `PagedResults`, `LocalizedData`, `DateInterval` or `PatchableValue` in the Kotlin Multiplatform, Android and Spring Boot targets, also next to an operation that returns pages. The services used the runtime's type of that name instead, so most of these contracts did not compile. A model of the package still cannot have such a name, because it would share a package with the runtime; generation now fails and names it. An explicit [type mapping](#customize-type-mappings) to another type still replaces the model.

### Clients keep credentials on the origin of a request

When a redirect leads to [another origin](#redirects-to-another-origin), every generated client now drops every header of the app, `Cookie` included, except those for content negotiation and the body. Redirects on the same origin do not change. Regenerate each client, also the one whose runtime other clients use. If an endpoint of your API redirects to a server that needs one of these headers, call that server through an operation with a `.runtime` path.

In Deno and Bun, a redirect to another origin with a user name or password in its URL now fails, as in Node.js and browsers.

### Types with one name in servers

Express used to refuse two types with one name. It now puts the name of the module in front of both, and the name of the service when that is not enough: `V1CatalogProduct` and `V2CatalogProduct`, or `CatalogItemsSummary` and `CatalogStoresSummary`. A type of the package keeps its own name, and so do names that do not clash. A clash that remains, such as two inline types in one model, is still refused.

Vapor and Spring Boot refused types with one name that several API majors share, or that the package declares for each major. [API majors](#api-majors) says where these types go. This does not rename types of contracts that were accepted before. An operation in Vapor can now use a type that another module declares, as in Spring Boot and Express.

A `pathPrefix` of `/` or `/api/` used to give paths such as `//v1/items`, except in Vapor. `validateContract()` checks a contract with API majors as the servers generate it, instead of reporting operations with one name in different majors as duplicates.

### References to models that nothing declares are refused

Every generator now refuses a reference to a model that is in no `references` or `commonReferences` list. The Swift client and Vapor already did for operations. Elsewhere the generated code did not compile, or, in the TypeScript client, Express and OpenAPI, the model was generated although it was not registered. Add the model to the `references` of the service, the module or the package. For a type of your application, such as one with an Express schema binding, write `.reference(typeName: "ExternalUser", strict: false)`.

Models that refer to themselves now generate for every target, see [Recursive models](#recursive-models). In Express, their data is validated, while references by identifier used to need a schema binding.

In Vapor, a model that others only referred to by identifier can get a longer name when one of them is registered first: `ShopOrdersOrderBuyer` instead of `ShopOrdersBuyer`, as with `.asRef`. Register it before the models that use it to keep the name.

### OpenAPI documents describe what the servers send

These parts of the [OpenAPI document](#openapi-documentation-integration) change, so code generated from it changes too. The servers and their JSON do not.

- `PagedResults` and `LocalizedData` have their properties. Their components were empty objects. A component whose content is not a model is named after it: `LocalizedData` of strings is `LocalizedDataString` instead of `LocalizedDataValue`.
- Unsigned integers have the formats `uint32` and `uint64` instead of `int32` and `int64`, and integers below 64 bits have a range.
- Defaults are on properties instead of on enum components, use the enum's value in JSON, and are gone from the bodies of `PATCH`.
- Each variant of a dynamic object is a component whose name ends in `Variant`. A model or another variant with the same name is refused; rename one of them.

### OpenAPI documents are valid for more contracts

These parts of the [OpenAPI document](#openapi-documentation-integration) change. The servers and their JSON do not.

- All names from the contract are quoted. Readers used to take names such as `1.0`, `Null` or `yes` for another value.
- Two operations with the same `operationId` get new ones, with `_` between the names of the module, service and operation. Every other `operationId` stays the same.
- Component names are ASCII. A type whose name has other characters gets another component name.
- The component of a channel message is named after the message's property name instead of its wire name. They only differ if you set `propertyName`.
- `Authorization` is no longer a header parameter of secured operations. It is only the `apiKey` security scheme.
- Generation now fails when two types would be the same component, including types made from a generic such as `PagedResults`, and when a public operation or model names a type of an internal module without its schema. Rename one of the types, or move the type out of the internal module.
- `OpenApiYamlPackageGeneratorError.duplicateSchemaName` also has the names of both types.

### Patch models only exist with a patch operation

An `ApiRestResource` whose `operationTypes` leave out `.patch` no longer generates its `Patched…` model, which nothing used. If one of your own operations takes the resource's `patchableDatatype`, register it in the resource's `references`.

### Kotlin Multiplatform refuses clashing Swift names

Generation now fails when two types of the Kotlin Multiplatform client would get the same [Swift name](#swift-names). Kotlin/Native used to append an underscore to one of them. Rename the module, service, operation or model the error names.

The generated Gradle project now declares the libraries in its public API with `api(…)`, so an app can remove the dependencies it only declared for the client.

### Paths mean the same in every target

The text of a relative path is now [plain text in every target](#text-in-relative-paths):

- **Every target** refuses a relative path with `?` or `#`. Vapor and Spring Boot ignored what follows, and the others took it for a part of the path or lost it. Declare a query parameter instead, or use an absolute or runtime URL. Empty segments, `.`, `..`, and two placeholders without text between them are refused too.
- **Express** servers used to read path text as a pattern: `/items:batch` and `/users/{user-id}` were wrong or never matched, and `/fn(x)` or `/a+b` stopped the server at startup. Routes are also case-sensitive now, as in Vapor and Spring Boot. They are registered on a router of their own, which `registerGeneratedRoutes` adds to your application.
- **Vapor** servers now match paths with spaces and non-ASCII characters. The generator refuses a placeholder in a part of a segment, such as `/files/{name}.json`, which used to answer `404`.
- **Spring Boot** servers now match `*` and other special characters literally. The generator used to refuse them.
- **Swift clients** used to crash on a path with a parameter and a space or non-ASCII character, and encoded such a path twice when it had no parameter. The `requestPath` of a request is now percent-encoded.

### Operations with the same route are refused

Every generator now refuses two operations with the same method and path, whatever the names of their placeholders. Such a contract used to generate a server that answered `500` or never reached the second operation, or that did not start. Remove one of the two operations, or give it another path.

Operations that name the same placeholder differently, such as `GET /users/{id}` and `GET /users/{user_id}/posts`, no longer stop a Vapor server from starting. OpenAPI documents now have one path for `GET /users/{id}` and `DELETE /users/{user_id}`, so a path parameter can have another name than before in the document.

### Statuses that contradict each other are refused

Only the Express generator used to check [success responses and public errors](#statuses-with-their-own-response), and no generator refused all repeated statuses. OpenAPI documents then had duplicate keys, or left out the response of a status that the operation did not accept. Every generator now refuses repeated and overlapping statuses, public errors outside 400 to 599, repeated required headers, and success responses for a status that is not acceptable. The error is an `ApiValidationError` that names the operation and the status, also in Express, where it was `TypeScriptBackendGeneratorError.invalidPackage`. Remove the repeated status, or add the missing one to `acceptableStatuses`.

A success response with its own model now compiles in Express.

### Every generator refuses a `garbage` case or variant

A string enum or dynamic object that tolerates unknown values cannot declare a case or variant named `garbage`, because [the generated code adds one](#unknown-enum-values-and-fields). Only the Swift, Vapor and Kotlin generators refused it. TypeScript, Express and OpenAPI now do too. Rename it, or pass `supportGarbage: false`.

### References by name need one model with that name

A reference that only has a name, such as `.reference(typeName: "Category")`, stands for the model with that name. When several models had it, Spring Boot could use the wrong one, Express did not validate the data, and most other generators failed or generated code that did not compile. Every generator now refuses such a reference with an error that names the places that declare a model with this name. Refer to the one you mean with `.asRef`, or with its `uuid`.

### Contracts that could never work are refused

These contracts used to generate code that failed on every call, or that ignored a part of the contract. Every generator now refuses them with an `ApiValidationError` that names the operation or the property:

- A header name that HTTP does not allow, such as `X Trace:Id`.
- A fixed boolean value (`ApiModelPropertyConstraint.booleanLiteral`) on a property that is not a boolean.
- A part in `withTextMultipartParts` that the operation does not declare. OpenAPI documented the misspelled part as binary.
- A maximum below 1 in `withMaxMultipartParts`.
- A JSON response without a data type, `.json(nil)`, which only TypeScript, Express and OpenAPI accepted. Use `.none` for an operation without a response body.

Two generators refuse a contract that only they cannot support:

- Express refuses a public error whose data has an external type, or a generic one other than `PagedResults`. The server sent such data without validating it, undeclared fields included. Declare the model in the contract.

A dynamic object whose data property is named `extra`, or has the same name as its alternate, was refused by mistake. Every generator now accepts it.

### Dynamic objects keep unknown variants and refuse invalid known ones

In the Swift client and Vapor, the `garbage` case of a dynamic object now has a value, `garbage(GeneratedJSONValue)`, with the full JSON of the unknown variant. It used to lose the discriminator and the payload, and encoded as `__garbage__`. This is a source change: `case .garbage:` still matches, but code that creates or compares a bare `.garbage` needs the value.

Every client, Vapor and Spring Boot used to turn anything they could not decode into `garbage`. That now happens only for [a discriminator no variant declares](#unknown-enum-values-and-fields). A declared variant that does not fit its type is a decoding error in the clients and a `400` from the servers, so peers that send incomplete variants start to fail. String enums of a Vapor server also refuse numbers and other JSON types, which used to be `garbage`.

Vapor's `GeneratedJSONValue` keeps numbers exactly: `number` holds a `Decimal` instead of a `Double`, and the new case `double` holds numbers outside the range of `Decimal`.

### Kotlin names that clashed with generated members

Enum values, dynamic-object variants, events and messages named `companion` or `serializer` are now `Companion_` and `Serializer_` in all Kotlin targets. Most did not compile before, but a `serializer` value of an enum without garbage and a `companion` or `serializer` event of a Kotlin Multiplatform client did, and are renamed. An integer enum value without a name is now `Minus1` instead of `_1` when it is negative. The JSON does not change. See [Kotlin type names](#kotlin-type-names).

### Default statuses of typed responses

`.post`, `.postMultipart` and `.delete` no longer accept 204 and 205 by default when the operation has a typed response, because those statuses have no body. The Kotlin and TypeScript generators used to refuse such an operation; the servers and OpenAPI documents no longer declare these statuses for it, and the Swift client reports them as unexpected. If a server does send one, list it in `acceptableStatuses`.

### An `.int` is a `Long` in Kotlin

The Kotlin Multiplatform, Android and Spring Boot targets used to generate `Int` for `.int`, which has 64 bits in every other target: the clients could not send or receive `5000000000`, and Spring Boot answered it with `400`. They now generate `Long`, in models, parameters, arrays, maps, events, messages, and as the `rawValue`, `id` and `fromValue` argument of integer enums. The JSON does not change.

This changes the types in your Kotlin code. After regenerating, write `5L` or `count.toLong()` where the compiler expects a `Long`, and use `toInt()` where your code needs an `Int` and the value fits. To keep `Int`, declare the value as `.int32` in the contract; the servers then refuse larger values. Integer enums always use `Long`.

In Kotlin, defaults now also compile for `.int` values and integer enum values of more than 32 bits, and for the smallest `.int64`. The TypeScript client generator now refuses an integer parameter default that a `number` cannot hold exactly, naming the parameter. It used to round it, and send for example `9223372036854776000`, which no 64-bit parser accepts.

### Kotlin targets accept common and repeated type names

Models can now have names such as `List`, `Unit`, `Request` or `HttpStatus` in the Kotlin Multiplatform, Android and Spring Boot targets, models of different scopes can share a name, and events and messages can be named like the type of their data. A dynamic-object variant can also have the name of its payload type. That used to compile, but every valid value was decoded as `Garbage`, or refused without `supportGarbage`. See [Kotlin type names](#kotlin-type-names). Public names do not change. Generated files no longer import the types of a model's properties, and the Android mocks import models instead of writing their full names.

### Every server reads parameters by the same rules

Generated servers used to disagree on spaces and empty items in arrays, repeated parameters, and empty values. They now follow [one set of rules](#parameter-values-on-the-wire). After regenerating, check these changes:

- **Clients** send an empty array as an empty value. The Swift, Kotlin and TypeScript clients used to leave an optional one out, so a server with a default used the default instead.
- **Clients** refuse header values that are not printable ASCII.
- **Vapor** servers read query names with brackets, such as `filter[name]`, which were always missing before. They answer `400` to a query value whose percent-encoding is not valid UTF-8, such as `%FF`, and to a repeated number. An empty value of an optional array is now an empty array, no longer `nil` or the default.
- **Spring Boot** controllers take every parameter as a `String` or a `List<String>` and convert it themselves, which only matters if you call controller methods directly. Spring's own forms are answered with `400`: booleans such as `yes`, `on` or `1`, hexadecimal numbers, and numbers with spaces around them. An empty value of an optional unsigned number, enum or date is now missing instead of a `400`.
- **Express** servers treat an empty value of an optional number, boolean, enum or date as missing instead of a `400`, and drop spaces around array items.

### Generated files name their generator

The marker of a generated file now ends with the generator's name, such as `// Generated code. Do not edit. Generator: TypeScriptBackendGenerator.`, so the first regeneration changes one line in every file. A generator refuses to replace or delete the files of another one, for example when the TypeScript client and the Express backend both write to `src/generated`, or two standalone Kotlin projects share a root directory. Such a setup used to lose files without an error. Give each generator its own directory. Files written by an older version do not name their generator, and any generator still replaces them.

Swift client files now have one marker, in their first line, instead of one on some declarations. Files with a dynamic object had none, so generating them again with `.replaceManagedFiles` failed. The generator recognizes those files, so nothing has to be deleted by hand.

### Names that differ only in case are refused

A contract with two types or operations such as `UserId` and `UserID` used to lose a file on macOS, and the Swift client also lost it in `generatedFiles()`. Every generator that writes a file for each now throws an error that names both files, on Linux too. Rename one of them. The TypeScript and OpenAPI generators still accept such names.

The Swift client generator refuses an output directory that is a file, instead of deleting that file. It writes through a symbolic link to a directory, instead of replacing the link, and replaces the contents of the directory rather than the directory itself, so it can write to the current directory.

### Times always have seconds

The Kotlin Multiplatform, Android and Spring Boot targets used to leave out the seconds of a `.time` value on a whole minute: `09:00` instead of `09:00:00`, which generated Swift clients do not read and generated Vapor and Express servers refuse. They now always write `HH:mm:ss`, in parameters, bodies, stream events and channel messages, and still read a time without seconds. In generated models, properties of this type are now declared as `ApiLocalTime`, an alias of `LocalTime` that needs no change in your code.

Generated Vapor servers now answer `400` when a day is not exactly `yyyy-MM-dd` or a time is not exactly `HH:mm:ss`. Before, a body could bring any text to your service, and parameters such as `2024-2-3` or `+1:+2:+3` were accepted.

The OpenAPI document now declares times as `format: time-local`. `format: time` means a time with a time zone, which no generated server accepts. Regenerate clients that you build from the document.

### Swift clients send date parameters

Generated Swift clients did not compile with a `.date` parameter, or with a `.dateTime` parameter in a query, header or cookie, and sent `.dateTime` path parameters without a time zone, which every generated server refuses. Both now work in every location, in UTC, whatever the locale, calendar and time zone of the device. See [Dates and UUIDs on the wire](#dates-and-uuids-on-the-wire).

### Kotlin targets write nested binary data as base64

The Kotlin Multiplatform, Android and Spring Boot targets used to write binary data as a list of numbers, and to refuse base64, everywhere but in a direct property: inside arrays, maps, `PatchableValue`, dynamic objects, stream events and channel messages. They now use base64 everywhere, like the other targets and the OpenAPI document. If you generate both a Kotlin client and a Spring Boot server from a contract with such data, regenerate and deploy them together; also convert JSON you stored in the old form.

In generated models, binary properties now have the type `Base64ByteArray`, an alias of `ByteArray` that needs no change in your code. Models, events and messages that hold binary data at any depth now compare it by content.

### Swift clients and Vapor servers keep milliseconds and write UUIDs in lower case

Generated Swift clients and Vapor servers used to cut JSON dates to whole seconds and to write UUIDs in upper case. After regenerating, the text on the wire changes: `2026-12-24T10:20:40Z` becomes `2026-12-24T10:20:40.123Z`, and `3F2A9C1E-…` becomes `3f2a9c1e-…`. Check peers that compare these as text or cannot read a fraction, such as a client whose `JSONDecoder` uses `.iso8601` on an older platform. See [Dates and UUIDs on the wire](#dates-and-uuids-on-the-wire).

### Swift clients read and write `LocalizedData` like every other target

Generated Swift clients now require roundtrip-swift 3.0.0. Its `LocalizedData` is `{"values": {"en": "Hello"}}` in JSON, as in every generated server, every other client and the OpenAPI document. It used to be `{"en": "Hello"}`, so a Swift client could not exchange localized data with a generated server. If your Swift client talks to a server that you wrote for the old format, or stored such JSON, convert it.

### Kotlin targets keep every wire name

The Kotlin Multiplatform, Android and Spring Boot targets used to lose the wire name of a property whose contract gives the same `rawName` and `propertyName`, when Kotlin spells that name differently: `created_at` was sent as `createdAt`, and `created_at` was ignored when received. The wire name is now always kept. If you generate both a Kotlin client and a Spring Boot server from such a contract, regenerate and deploy them together.

### Spring Boot accepts every valid parameter value

Generated Spring Boot controllers now accept the whole range of unsigned integer parameters, alone and in arrays, and answer `400` to negative and too large values. Before, arrays got a `500`, the upper half of the range got a `400`, and `-1` reached the service as the largest value.

The generated application entry point now lets path parameters contain an encoded `/` or `\`. If your application has its own entry point, add the setup in [Slashes in Spring Boot path parameters](#slashes-in-spring-boot-path-parameters).

### Express servers use `bigint` for integer enums everywhere

In a generated Express server, an integer enum used to be a `number` when it came from a path, query, header or cookie parameter and a `bigint` when it came from a body. It is now a `bigint` in every location. After regenerating, compare enum parameters with `1n` instead of `1`; the compiler reports the places to change. Responses with a status or headers must come from `generatedResponse(...)`; an object literal with `kind: "generated-response"` no longer works.

### Spring Boot controllers read and write JSON bodies themselves

Generated Spring Boot controllers used to leave JSON bodies to Spring's message converters. A malformed date, time, integer enum or binary value got a `500`, and some whole bodies were not the JSON that the contract describes: strings, UUIDs, URLs and binary data, and dates and unsigned integers, also in lists and maps. After regenerating, malformed bodies get a `400` and every body has the JSON of the same type in a model. A client written for the old form, such as one that sends a bare string without quotes, has to send JSON. Controller methods now take and return `ByteArray` for these bodies, which only matters to code that calls a controller or wraps its body, such as a `RequestBodyAdvice`. See [Spring Boot JSON bodies](#spring-boot-json-bodies).

### Vapor security and services see the same headers and cookies

In a generated Vapor server, `GeneratedSecurityRequest` and the service request used to read repeated headers and cookies in different ways. They now share one `GeneratedRequestHeaders`. Regenerate the server, then check your `GeneratedSecurityMiddleware`:

- `request.headers` is no longer a dictionary. Reading a header by name works as before and now ignores case; code that iterates over the headers has to name the ones it needs.
- Cookie values, in the middleware and in the service, are already percent-decoded. Remove your own decoding.
- `GeneratedSecurityRequest` is created with `init(request:headers:operationID:)`, which matters only to tests that build one.

A request that repeats `Authorization` gets a `400`. See [Vapor security](#vapor-security).

### Vapor servers check the media type of JSON bodies

Generated Vapor servers used to decode the body of a JSON operation as whatever the request's `Content-Type` said, including form data. They now answer `415` to anything but `application/json` and `+json` media types. Regenerate the server to get the check. See [Vapor request bodies](#vapor-request-bodies).

### Spring Boot event streams and message channels run on virtual threads

A generated Spring Boot server used to write event streams and message channels on `Dispatchers.IO`, so a few dozen clients that did not read could stall every stream and channel. It now collects each `Flow` on virtual threads, which need JDK 21 or later (generated projects use 25), and starts an event stream's `Flow` only once the response is open. `generated.message-channels.send-timeout` is new. Regenerate the server to get the fix. See [Spring Boot event streams](#spring-boot-event-streams) and [Spring Boot message channels](#spring-boot-message-channels).

### Event streams that fail are no longer reported as complete

When a stream of an Express server failed, the Swift client on Apple platforms saw it end without an error. It now gets an error. A timeout inside the `Flow` of a Spring Boot service used to end an event stream normally and to close a message channel with `1001`; it now aborts the stream and closes the channel with `1011`. Regenerate the servers to get both. Failures of Vapor and Spring Boot servers stay invisible to the Swift client on Apple platforms, so see [Streams that are cut off](#streams-that-are-cut-off) if your contract has event streams.

### Vapor and Spring Boot servers require a security middleware

Generated Vapor servers used to accept every request to `.secured` and `.optional` operations until a `GeneratedSecurityMiddleware` was supplied, and Spring Boot servers declared an accept-all fallback bean. A package with such operations now refuses to start without a middleware, like the TypeScript backend: the Vapor `routes` functions have no default for `security`, `configure` throws `MissingSecurityMiddlewareError`, and Spring Boot has no fallback bean. Pass or declare your middleware, or `AllowAllGeneratedSecurityMiddleware` to accept every request. Spring Boot controllers whose operations are all unsecured no longer take a `security` constructor argument. See [Vapor security](#vapor-security) and [Spring Boot security](#spring-boot-security).

The Spring Boot middleware now runs before Spring binds the request, so an unauthenticated request with a missing parameter or a malformed body gets the middleware's response instead of `400`.

### Spring Boot starts without every service

The generated `NotImplemented…` services were meant to answer `501` until you implement them, but removed themselves in applications that use component scanning, which then failed to start. They now work, so a service you forget to implement no longer stops the application from starting.

### API majors

Operations are unversioned unless marked with `versioned(_:)`, so existing contracts generate the same code. Code that constructs a replacement `ApiOperation` must pass `majors: operation.majors` explicitly; built-in operation-copy helpers preserve it. Generate clients and OpenAPI from `package.major(_:)` once any operation is versioned. See [API Majors](#api-majors).

Kotlin Multiplatform and Android client generators now remove stale generated files only inside their base package, so clients of several majors can share a source root. Generated files left in another package after changing `basePackage` must be deleted by hand.

The TypeScript client generator now removes stale generated files only directly in its source directory, not in its subdirectories, so another client can be generated inside it. Generated files left in a subdirectory by an older layout must be deleted by hand.

Server generators follow the same rule. Spring Boot removes stale files only inside its base package, the TypeScript backend only directly in its source directory, and Vapor only in its own module, so other generated code can live next to them. After changing the base package, the source directory or the Vapor module name, delete the previous output by hand.

### Generated servers have their own body limits

Generated Vapor routes used Vapor's `app.routes.defaultMaxBodySize`, 16 KB by default, and Express routes accepted 100 kB. Both now accept 1 MB of JSON and 20 MB of binary data, files and multipart forms, and the generated Spring Boot `main` accepts multipart uploads of 20 MB instead of 1 MB per file. If you raised `defaultMaxBodySize` above that for generated Vapor routes, set `app.generatedBodyLimits` instead. See [Request Body Limits](#request-body-limits).

### Files and binary bodies can have any content type

- Generated Spring Boot servers accept a `.file` of any media type, not only `application/octet-stream`, and the TypeScript backend also accepts one without a type. OpenAPI documents now declare `*/*` for files.
- The TypeScript client sends a file with its own type, or `application/octet-stream`. It sends the bytes of a `.binary` body unchanged even when its media type is `application/json`, and gives a multipart part the `contentType` of its `ApiFileContent`.
- Client requests with a wildcard media type, such as `.binary(mimeType: "image/*")`, have a new required `contentType` property. Before, clients sent `image/*` itself, which is no valid content type. Regenerating makes the compiler report the calls to change.

### Servers read repeated multipart parts

Parts declared with `withRepeatedMultipartParts` were only documented as arrays: Vapor and Spring Boot kept one of them. The Vapor property of such a part is now `[GeneratedMultipartPart]`, and the Spring Boot request body of an operation with repeated parts is a `Map<String, List<GeneratedMultipartPart>>`. Operations without repeated parts keep their types. Vapor now also reads parts without a filename, which used to be missing, and reports the content type each part declares.

### Every generator validates the contract the same way

Each generator used to check a contract with its own rules, and the TypeScript and OpenAPI generators missed some of them, such as a model that declares a property twice. All of them now call `ApiPackage.validateContract()`, which you can also call yourself, and throw `ApiValidationError` for a contract that is wrong whatever the target: duplicate properties, enum values, parameters, operations or routes, paths that not every target can send or match, path placeholders without a parameter, header names that HTTP does not allow, statuses that are invalid or contradict each other, multipart options for a part that does not exist, a maximum number of parts below 1, or a fixed boolean value on a property that is not a boolean. A generator's own error type is left for the names it generates and for its options, so `emptyAcceptableStatuses` and `invalidAcceptableStatus` are gone from the Kotlin and TypeScript client error types. The rules cover every operation of the package's own modules, including the ones a server generator skips because their URL is absolute.

### TypeScript clients accept client-only statuses and send the headers and URLs you give

- The TypeScript client ignored `withClientOnlyAcceptableStatuses`: such a status threw an `ApiError`. It now returns a response, like the other clients, so code that caught that error must check `response.statusCode`. As in the Kotlin generators, a typed response with a client-only status that has no body, such as `204`, is refused.
- A request header now replaces a default one that differs only in case, also in the Kotlin Multiplatform client. Before, servers received both values, such as `default, explicit`, and a default `Content-Type` broke multipart uploads. The native Android client now also keeps the type of a body when there is a default `Content-Type`.
- A query parameter is added to an absolute or runtime URL even when the URL has one with the same name. It used to replace that one, and to encode the whole query again.
- A base URL with a double slash, such as `https://example.com//api`, no longer calls the host `api`.

### TypeScript clients convert every value of a body

A response, event or server message that is a date, a URL or binary data now has the type its declaration says; it used to be the string on the wire. The models inside `LocalizedData`, and those inside a `PagedResults` that you send, now use their mapped property names, such as `zipCode` for `zip_code`. If your code converts these values itself, remove that. Bodies that are single values, or lists or maps of them, and dynamic objects without garbage now compile.

### Generated TypeScript passes strict compiler options

The TypeScript client and Express servers now compile in a project that uses options such as `verbatimModuleSyntax`, `erasableSyntaxOnly` or `exactOptionalPropertyTypes`; the guide lists them under "Standalone and Existing Projects". Generated files import only what they use. Optional properties are declared as `name?: string | undefined`, which is the same type as before unless your project uses `exactOptionalPropertyTypes`: a value you read from one can then be `undefined`.

### TypeScript type mappings replace the model

A type with a TypeScript mapping no longer gets a generated model, decoder or encoder, even when the contract declares it, and the client no longer converts its values. If you import that model from the client, import your own type instead. The `imports` of a mapping are now also written to `operations.ts`, and only to the files that use the type. A model named `DateInterval`, `LocalizedData`, `PagedResults` or `PatchableValue`, which did not compile, is now generated.

### TypeScript targets keep the names of the contract

Models named like a built-in, Express or generated type, such as `Date`, `Record`, `Request` or `Promise`, now compile in the TypeScript client and in Express servers. Three generated names change:

- A property or parameter named like a Swift keyword keeps its name: `class`, `default` or `in` instead of `Class`, `Default` or `In`. Names on the wire do not change.
- An extra property of a dynamic object named `payload` or `objectType`, which did not compile, is `payload_` or `objectType_`.
- `routes.ts` of an Express server imports the models as a namespace, and the codecs that only generated files call have an underscore, such as `decodeValidated_User` for `decodeValidatedUser`.

The Express generator now refuses two operations with the same handler name, and names both. An enum parameter with an external type needs an `input` schema binding, like every other external type.

### TypeScript clients keep the base URL's path

The TypeScript client used to drop the path of `baseUrl`, unlike the other clients. It now appends operation paths to it. If your `baseUrl` has a path that the client was ignoring, remove it.

### Clients call only the endpoint an operation declares

Every generated client now refuses a path parameter that is empty, `.` or `..`, and the Swift and Kotlin clients no longer send headers with a next-page call to another origin. Swift next-page calls accept a relative `next`, like the Kotlin ones. If your API pages through another host that needs credentials, call it through an operation with a `.runtime` path. `ApiRequestPath` has a new case, `NextPage`, which a `RestClient` of your own must handle.

### TanStack Query keys start with the API major

The keys of the generated TanStack Query helpers for versioned operations now start with the API major: `["CatalogProductsApi", "get_", request]` becomes `["v2", "CatalogProductsApi", "get_", request]`. Code that writes such keys by hand, for example to invalidate queries, must be updated; use the generated `…Key` functions instead. A persisted cache is not read any more for these queries. Every helper takes an optional key prefix as its last argument. The TypeScript client generator now refuses services and operations that generate the same names, which used to give code that did not compile. See [TypeScript Client Integration](#typescript-client-integration).

### Kotlin Multiplatform encodes JSON request bodies itself

The Kotlin Multiplatform client used to leave JSON request bodies to the `ContentNegotiation` plugin of the app's `HttpClient`. Without it, as in a client created from Swift, every operation with a JSON object body failed. With it, a body that is a bare string, UUID or URL was sent without quotes, and unset `.omittable` properties were sent as `null`. The generated runtime now encodes the body. You can remove the plugin if only the generated client uses it; a `Json` you configured on it no longer changes request bodies. `ApiRequest.bodyType` is now a `KSerializer` instead of Ktor's `TypeInfo`: in a request you wrote yourself, replace `typeInfo<T>()` with `apiBodySerializer<T>()`.

### Kotlin uploads are complete and well-formed

The Kotlin Multiplatform client now writes one `Content-Disposition` with one name per part, so servers receive its uploads. Both Kotlin clients check required parts on every multipart operation, also when none is optional, and throw `ApiError.MissingRequiredPart` for a missing one: declare a part you leave out with `withOptionalMultipartParts`. The Android client no longer labels a part without a content type as `application/octet-stream`; pass `contentType` if your server needs it.

### Kotlin clients publish every `ApiError` without blocking calls

A collector of a Kotlin client's `errors` flow that is slow or stuck no longer stops API calls: the flow keeps the latest 64 errors and drops older ones. Both clients now also publish an invalid path value and a missing next page. In the Android client, an exception from your `ApiKeyProvider` becomes an `ApiError` (`Transport` for an `IOException`, `InvalidRequest` otherwise), so catch that instead of the exception itself. `ApiError` gains `MissingRequiredPart`; a `when` over every `ApiError` must handle it.

### Kotlin Multiplatform status errors carry the response

`ApiError.UnexpectedStatusCode` gains a `response: ApiResponse?`, as on Android, so an app can read an error body. Swift code that constructs this error must pass it.

### Kotlin Multiplatform response serializers

The Kotlin Multiplatform runtime's `ApiResponseType` gains a `serializer: KSerializer<T>` parameter, which generated services pass, and `KtorRestClient` and `apiKoinModule` default `bodyCodec` to the generated `JsonBodyCodec`. A `BodyCodec` that maps `typeName` to a serializer keeps working but can use `responseType.serializer` instead. Code that constructs an `ApiResponseType` itself, such as a test double, must pass the serializer.

### Kotlin Multiplatform Swift names

Generated Kotlin Multiplatform operations and models now set their Swift name with `@ObjCName`, prefixed by their module and service, so an iOS app sees `CatalogProductsGetOperation` and `CatalogProductsProduct` instead of `GetOperation_____` and `Product`. Rename these types in Swift code. API, service and module types keep their names. See [Swift names](#swift-names).

### Spring Boot projects import the BOM with Gradle platforms

Generated Spring Boot projects target Spring Boot 4.2, Kotlin 2.4 and a JDK 25 toolchain, and import the Spring Boot BOM with `implementation(platform(SpringBootPlugin.BOM_COORDINATES))` instead of the `io.spring.dependency-management` plugin. `KotlinSpringBootGradleOptions` no longer takes `dependencyManagementVersion`; remove that argument. Regenerate standalone projects to pick up the new `build.gradle.kts` and version catalog, and build with JDK 25.

### String enums tolerate unknown values by default

`supportGarbage` now defaults to `true` for every string enum. Regenerated enums gain a `garbage` case, and decoding an undeclared value no longer fails in the Swift, Kotlin Multiplatform, Android and TypeScript clients or the Vapor and Spring Boot servers. Exhaustive `switch`/`when` statements over these enums must handle the new case. An enum that already declares a case named `garbage` or a raw value `__garbage__` now fails validation; pass `supportGarbage: false` to keep the previous strict behavior. See [Unknown enum values and fields](#unknown-enum-values-and-fields).

`ApiTypeSchema.dynamicObject(...)` now defaults `supportGarbage` to `true` as well. Regenerated dynamic objects gain a `garbage` variant, so exhaustive `switch`/`when` statements over them must handle it, and a dynamic object that declares a `garbage` variant or a `__garbage__` raw value now fails validation. Pass `supportGarbage: false` to keep the previous strict behavior.

URL properties now follow the same requiredness rules as other property helpers. `ApiModelProperty.url("website")` is required; use `.optional` or `required: false` to retain the earlier optional behavior. `.mandatory` always makes the property required, including URLs. This can change generated model initializers and decoding behavior, so declare nullable fields explicitly.

Field-selection support has been removed: `fieldsQueryParam`, `fieldsQueryParamValues`, and the dynamic-object `published` and `publishDataPropertyNameFirst` parameters are no longer available. Remove those arguments and helper calls from schema declarations. The generator no longer supplies or rewrites `fields`/`optional_fields` queries. Dynamic Kotlin constructors use the former default order: extra properties before the payload. Independent `.unpublished` model-property visibility remains available.

Existing array initializers, resource identifier arguments, REST default security and pagination, and Swift whole-directory writes remain available. Adopt builders and named configuration incrementally.

### Backend-only operations

Operations target all generators by default. Append `.backendOnly()` to an operation to keep its server route and OpenAPI definition while excluding its Swift, Kotlin, Android, and TypeScript client APIs. Built-in operation-copy helpers and REST resource sub-operations preserve this audience. Code that constructs a replacement `ApiOperation` must pass `audience: operation.audience` explicitly.

Client generation also removes models reachable exclusively from backend-only operations, including parameter, success-response, and public-error dependencies. Shared client dependencies and independently declared models remain. Services whose operations are all backend-only do not produce empty client APIs; retained shared models are moved to module references when necessary.

### Internal operations

Operations and modules are public unless marked with `.internal()`, so existing contracts produce the same OpenAPI document. Built-in operation-copy helpers, REST resource sub-operations and API major resolution preserve the mark. Code that constructs a replacement `ApiOperation` must pass `isInternal: operation.isInternal` explicitly. See [Internal operations and modules](#internal-operations-and-modules).

### TypeScript backend middleware and thrown errors

`GeneratedRouteOptions.operationMiddleware` accepts generated handler names as keys. Middleware runs in this order: security-policy middleware, operation middleware, context construction, body parsing, generated input decoding/binding, and the endpoint handler. An operation without a registered handler installs no middleware.

An optional `mapError(error)` hook maps application failures to `GeneratedMappedError`: a numeric `status`, optional mapped DTO `value`, and optional `headers`. `GeneratedPublicErrorBody` is the generated union of declared public-error DTOs. One mapper can serve the entire API; application code does not repeat allowed statuses per operation.

Each generated route catches middleware, context, parser, input, and handler failures. It validates the mapped status against that operation's public-error declarations and uses the declared encoder, including stripping undeclared fields. A declared bodyless error such as 408 discards the mapper's body. Headers are applied only after the body validates. Returned generated error responses use the same serializer.

Unmapped errors, undeclared statuses, mapper failures, and invalid error payloads become `GeneratedValidationError` with phase `output`, which is forwarded to the host's sanitized internal-error middleware. Output validation failures bypass the mapper. The host must never expose these internal validation details or their causes. Routes without a mapper preserve the existing Express error forwarding behavior. Hooks that directly complete a response retain application ownership of that response; use `next(error)` to opt into the generated public-error boundary.
