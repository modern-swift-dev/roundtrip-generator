---
title: "Where generated files go"
description: "How to lay out the packages, what a generator replaces or deletes, and how to preview its output."
group: Learn
order: 3
---

# Where generated files go

Describe the API in a small package of its own, not inside an app. That package imports `GeneratorModels` and the generators you need, builds one `ApiPackage`, and writes each target to its own directory:

```text
YourRepo/
  api-generator/        Swift executable package, depends on roundtrip-generator
  ios-app/
  web-app/
  backend/
  generated/
```

Commit the package with the contract. Commit the generated code only if that suits your project.

## What a generator owns

Every generated file has a marker that names the generator that wrote it. The marker decides what may be replaced:

- A generator never replaces or deletes a file that another generator wrote. It throws a `GeneratedFileOwnershipError` that names the other one. Give each generator its own output directory, or its own source directory or base package inside a shared project.
- The output directory can be new or existing, and you can reach it through a symbolic link. A link inside it can't lead generated files out of it.

The Swift client generator writes source files only. You own its `Package.swift` and its dependencies. The other generators can also write project files. See [Add generated code to an existing project](/docs/roundtrip-generator/documentation/existing-projects/).

## Choose what happens to existing files

The Swift client generator has three policies, which you pass to `write(outputPolicy:)`:

| Policy | Effect |
| --- | --- |
| `.replaceDirectory` | Replaces everything in the output directory, your own files included. This is the default. Use it only for a directory that holds nothing but generated files. |
| `.replaceManagedFiles` | Keeps files that you wrote, replaces the generated ones, and removes generated files that are out of date. It fails if a generated file would replace one of yours. |
| `.neverOverwriteExisting` | Fails if a file is already there. |

If writing the Swift client fails, the previous output is still there, as it was.

The Kotlin, Spring Boot, TypeScript, Express, and Vapor generators have an `overwritePolicy` in their options. It is `.replaceManagedFiles` unless you choose `.neverOverwriteExisting`. The OpenAPI generator always replaces the document that it wrote before, and no other file.

## Preview the output

Every generator has a `generatedFiles()` function. It returns the relative paths and contents, and does not create or change anything on disk:

```swift
import Foundation
import GeneratorModels
import SwiftApiGenerator

let status = ApiService(name: "Status", operations: [
    .get(name: "get", path: .relative("/status"))
])
let package = ApiPackage(
    name: "Example",
    targetDirUrl: URL(fileURLWithPath: "Generated"),
    modules: [ApiModule(name: "Meta", definitions: [status])]
)

let generator = ApiPackageGenerator(package: package)
for file in try generator.generatedFiles() {
    print(file.relativePath)
}
try generator.write(outputPolicy: .replaceManagedFiles)
```

Writing validates the contract first, so you do not have to. To check a contract without generating anything, call `validateContract()` on the package. It checks the rules that hold for every target. `ApiPackageValidator` checks the ones of the Swift client too.

## Regenerate in CI

Run the generator before you build what it writes, so that old output is noticed soon:

```sh
swift run --package-path api-generator ApiGenerator
swift test --package-path GeneratedApi
npm run --prefix generated/typescript build
./gradlew -p generated/kotlin build
./gradlew -p generated/spring build
swift build --package-path generated/swift-vapor
redocly lint --extends spec generated/openapi/openapi.yaml
```

Use the commands for the targets that you generate, and keep them close to your normal build. The last command uses [Redocly CLI](https://redocly.com/docs/cli).
