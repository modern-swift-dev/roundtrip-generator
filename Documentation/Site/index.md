---
title: "RoundTrip Generator"
description: "Describe an API once in Swift and generate its clients, server code, and OpenAPI document."
---

<a id="roundtrip-generator"></a>

A REST API is usually written several times: as routes and models on the server, as requests and models in the app for each platform, and as documentation. Nobody compiles these copies against each other. When one of them changes, the others are wrong until a request fails.

RoundTrip Generator writes them from one contract. You describe the operations and models in Swift, in a small command-line package. When you run it, it writes clients, server code, and an OpenAPI document that agree on every path, name, and format.

<a id="get-started"></a>

```swift title="main.swift"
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
            ApiOperation.get(name: "list", path: .relative("/users"), response: .array(user.asRef))
        }
    }
}

try ApiPackageGenerator(package: package).write(outputPolicy: .replaceManagedFiles)
```

This writes a Swift client with a `User` model and an `AdminUsersApi` service, whose `list` function sends `GET /users`.

<a id="generate-eight-output-formats"></a>

The same contract gives you clients for Swift, Kotlin Multiplatform, Android, and TypeScript, servers for Vapor, Express, and Spring Boot, and an OpenAPI document. [Targets and runtime dependencies](/docs/roundtrip-generator/documentation/targets/) compares them.

## When not to use it

- **Someone else writes the contract.** The contract is Swift code. The generator writes OpenAPI documents, but does not read them. If you only have an OpenAPI document, use a generator that starts from one.
- **The app and the server are both in Swift.** If no other platform uses the API, a package with shared `Codable` types can be enough.
- **The API is not JSON over HTTP.** The generator supports JSON bodies, files, binary bodies, and multipart forms, and also server-sent events and WebSockets. It has no GraphQL, gRPC, or XML.
- **You want a finished server.** The server targets write routes, models, and validation. Business logic and storage are yours.

## Compared with Swift OpenAPI Generator and hand-written clients

[Swift OpenAPI Generator](https://github.com/apple/swift-openapi-generator) also generates clients and server code from one description. It starts from an OpenAPI document and writes Swift. RoundTrip Generator starts from Swift and writes several languages, and the OpenAPI document too. With `URLSession` and `Codable`, you can write a Swift client without any generator.

| | RoundTrip Generator | Swift OpenAPI Generator | By hand |
| --- | --- | --- | --- |
| The contract | Swift code | An OpenAPI document in YAML or JSON | None, or a document that you keep up to date |
| Clients | Swift, Kotlin Multiplatform, Android, TypeScript | Swift | You write one for each platform |
| Servers | Vapor, Express, Spring Boot | Swift, with a transport for Vapor, Hummingbird, or AWS Lambda | You write the routes and checks |
| When code is generated | When you run your generator package | During the build, or with a command | Never |
| HTTP library of the Swift client | `URLSession`, through RoundTrip | Your choice, through a transport | Your choice |
| Needed at run time in Swift | [RoundTrip](https://github.com/modern-swift-dev/roundtrip-swift) in the client, only Vapor in the server | Its runtime library and a transport | Nothing |
| When an operation changes | Edit the contract, and generate again | Edit the document, and build again | Edit the server and every client |

Choose Swift OpenAPI Generator if you already have an OpenAPI document, or if every program that uses the API is in Swift. Write the client by hand if you call a few operations from one app. Choose RoundTrip Generator if you own the API, and programs in several languages use it.

## Which generated code needs RoundTrip

Only the Swift client. It uses the RoundTrip library for its requests, and you add that library to your package. The clients for Kotlin Multiplatform, Android, and TypeScript, the three servers, and the OpenAPI document stand alone. [Targets and runtime dependencies](/docs/roundtrip-generator/documentation/targets/) lists the libraries that each one uses.

## Next steps

- [Getting started](/docs/roundtrip-generator/documentation/getting-started/): from an empty package to a generated Swift client.
- [The parts of a contract](/docs/roundtrip-generator/documentation/contracts/): packages, modules, services, operations, and types.
- [Describe an operation](/docs/roundtrip-generator/documentation/operations/): the task you will do most.
- <a id="samples-and-validation"></a>[Sample projects](/docs/roundtrip-generator/documentation/repository-samples/): the output of all eight targets, in the repository.
