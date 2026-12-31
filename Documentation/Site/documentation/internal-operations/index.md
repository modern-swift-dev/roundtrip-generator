---
title: "Hide operations from clients or documentation"
description: "Keep an operation out of the generated clients, out of the OpenAPI document, or out of both."
group: Guides
order: 21
---

# Hide operations from clients or documentation

Every operation is generated for every target, unless you mark it. The two marks do not depend on each other:

| | Servers | Clients | OpenAPI document |
| --- | --- | --- | --- |
| No mark | Yes | Yes | Yes |
| `.backendOnly()` | Yes | No | Yes |
| `.internal()` | Yes | Yes | No |
| Both | Yes | No | No |

```swift
import GeneratorModels

let syncState = ApiTypeSchema.object("SyncState") { .string("cursor") }

let sync = ApiOperation.get(name: "syncState", path: .relative("/sync"), response: syncState.asRef).internal()
let report = ApiOperation.post(name: "report", path: .relative("/webhooks/report"), request: syncState.asRef).backendOnly()

let probes = ApiModule(name: "Probes", definitions: [
    ApiService(name: "Health", operations: [.get(name: "probe", path: .relative("/probe"))])
]).internal()
```

## Keep an operation out of the clients

Use `.backendOnly()` for operations that your apps never call, such as webhooks. The servers and the document keep it, and the Swift, Kotlin Multiplatform, Android, and TypeScript clients leave it out.

They also leave out the models that only such operations use, in parameters, responses, or public errors. Models that a client operation uses stay, and so do models that you declare without using them. A service with only backend-only operations has no client. If one of its models is still needed, the model moves to the references of its module.

## Keep an operation out of the document

Use `.internal()` for operations that your own apps call without a promise of compatibility, or for probes that only tests use. On an `ApiModule`, it marks every operation in the module.

The document leaves the operations out of `paths`. It also leaves out the schemas that only they use, and every schema that an internal module declares. A schema that a public operation also uses stays.

The OpenAPI generator refuses a contract whose document would describe a type that only an internal module declares, whether a public operation or model refers to it directly, through other models, or only by name. The error names the operation or model, the type, and the module. Move the type out of the internal module, or mark the operation internal.

## Copy an operation

The functions that copy an operation, REST sub-operations, and API majors keep both marks. If you create a replacement for an `ApiOperation` yourself, pass `audience: operation.audience` and `isInternal: operation.isInternal`.
