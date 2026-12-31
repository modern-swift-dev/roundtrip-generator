---
title: "Add generated code to an existing project"
description: "Write only sources into a module, app, or server that you already have."
group: Guides
order: 14
---

# Add generated code to an existing project

By default, the Kotlin, Spring Boot, TypeScript, Express, and Vapor generators write a whole project. If you already have one, choose `.existingProject(...)`. The generator then writes only the sources and their runtime files, and your project keeps its own configuration:

```swift
import Foundation
import GeneratorModels
import TypeScriptApiGenerator

let status = ApiService(name: "Status", operations: [
    .get(name: "get", path: .relative("/status"))
])
let package = ApiPackage(
    name: "Example",
    targetDirUrl: URL(fileURLWithPath: "../web-app"),
    modules: [ApiModule(name: "Meta", definitions: [status])]
)

try TypeScriptApiPackageGenerator(
    package: package,
    options: .existingProject(sourceDirectory: "src/api", flavor: .tanStackQuery)
).write()
```

Set `targetDirUrl` to the root of your project or module. This is where the sources go, and what you supply:

| Target | Existing-project source location, relative to `targetDirUrl` | Host-owned setup |
| --- | --- | --- |
| Kotlin Multiplatform | `src/commonMain/kotlin/<basePackage>` | Existing module Gradle configuration and dependencies |
| Android | `src/main/kotlin/<basePackage>` | Existing module Gradle configuration, manifest, dependencies |
| Spring Boot | `src/main/kotlin/<basePackage>` | Gradle configuration and application entry point |
| TypeScript | Configured `sourceDirectory` | `package.json`, `tsconfig.json`, root exports, flavor dependencies |
| Express | Configured `sourceDirectory` | `package.json`, `tsconfig.json`, the Express app, dependencies |
| Vapor | `Sources/<moduleName>` | Manifest, `configure.swift`, run target, Dockerfile |

Use the full initializer with `layout: .existingProject` when you need another option, such as an overwrite policy or mocks. A [type mapping](/docs/roundtrip-generator/documentation/type-mappings/) keeps the layout.

The Swift client is always source code only. The OpenAPI document is one file.

- **Kotlin Multiplatform and Android:** `targetDirUrl` is the root of the module, not of the Gradle project.
- **Vapor:** [call the generated `routes` function](/docs/roundtrip-generator/documentation/vapor-server/#check-credentials) from your configuration.
- **Express:** [register the routes](/docs/roundtrip-generator/documentation/express-server/#register-the-routes) with your application.

## Change the layout later

A generator does not delete the project files that it wrote before you chose `.existingProject`. Examples are the application class of Spring Boot and the `src/app.ts` of Express. Delete the ones that you no longer need yourself.

## TypeScript compiler options

Generated TypeScript, for the client and for Express, compiles with `strict` and with these options of the host's `tsconfig.json`, in any combination:

- `verbatimModuleSyntax`
- `erasableSyntaxOnly`
- `noUnusedLocals` and `noUnusedParameters`
- `exactOptionalPropertyTypes`
- `noPropertyAccessFromIndexSignature`
- `noUncheckedIndexedAccess`
- `noImplicitOverride`

With `exactOptionalPropertyTypes`, an optional property of a model, a request or the options still accepts `undefined`, which means the same as leaving it out. The samples and every edge-case contract are compiled with these options, which are listed in `samples/tsconfig.strict.json`.

## Source directories in a standalone package

Standalone TypeScript client and Express projects also support custom directories such as `src/client` and `lib/client`, with matching imports, package exports and compiler paths. The generators reject paths that collide with their own files.
