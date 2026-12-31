---
title: "Unknown enum values and fields"
description: "What a client or server does with an enum value, variant, or field that its contract does not have yet."
group: Learn
order: 5
---

# Unknown enum values and fields

Clients and servers meet peers that are older and newer than themselves. Adding an enum value or an object field must not break either side, so generated code tolerates what it does not know.

## Enum values

A string enum tolerates unknown values by default. A value that the enum does not declare becomes an extra case:

| Target | The case |
| --- | --- |
| Swift client, Vapor | `garbage` |
| Kotlin Multiplatform, Android, Spring Boot | `Garbage` |
| TypeScript client | `"__garbage__"` |
| Express | None. It refuses unknown values, as [ADR 1](https://github.com/modern-swift-dev/roundtrip-generator/blob/main/docs/adr/0001-typescript-backend-generation-boundary.md#exception-unknown-enum-values) explains. |
| OpenAPI | The enum has `x-supports-unknown-values: true`. |

Spring Boot passes an unknown value in a body, path, query, or header to the service as `Garbage`, and does not answer `400`.

Turn this off for an enum whose unknown values must be refused:

```swift
import GeneratorModels

let uploadState = ApiTypeSchema.stringEnum(typeName: "UploadState", values: [(name: "queued", rawName: "queued")], supportGarbage: false)
let state = ApiModelProperty.stringEnum("state", values: ["queued", "stored"], supportGarbage: false)
```

The `garbage` case is reserved: an enum that tolerates unknown values cannot declare a case named `garbage`, in any spelling that generates that name, such as `Garbage`, or a raw value `__garbage__`. Every generator refuses it. The case exists for decoding; do not send it.

## Variants of a dynamic object

A dynamic object is an object whose payload depends on a value in it, the discriminator. It tolerates unknown variants in the same way, also by default. A discriminator that no variant declares becomes an extra variant, which keeps the full JSON and encodes back unchanged:

| Target | The variant |
| --- | --- |
| Swift client, Vapor | `garbage(GeneratedJSONValue)` |
| Kotlin Multiplatform, Android, Spring Boot | `Garbage(raw)` |
| TypeScript client | `{ objectType: "__garbage__"; rawValue }` |
| Express | None. It refuses unknown variants. |
| OpenAPI | The object has `x-supports-unknown-values: true`. |

Only an unknown discriminator is tolerated. These are decoding errors in the clients, and a `400` from Vapor and Spring Boot:

- a declared variant with an invalid or missing payload or extra property
- a missing discriminator, or one that is not a string
- JSON that is not an object

As in any Kotlin model, a missing extra property that has an initial value gets that value in the Kotlin targets.

Pass `supportGarbage: false` to `ApiTypeSchema.dynamicObject(...)` to make an unknown variant a decoding error. A dynamic object that tolerates unknown variants can't declare a variant named `garbage`, or a raw value `__garbage__`.

## Object fields

Unknown object fields are ignored by generated Swift `Codable` models, the Android and Kotlin Multiplatform runtimes' `JsonBodyCodec`, the TypeScript client's decoders, and the Spring Boot server's JSON configuration. Kotlin Multiplatform models carry `@JsonIgnoreUnknownKeys`, so they ignore unknown fields whatever `Json` the application's `BodyCodec` decodes with. The annotation needs kotlinx.serialization 1.8 or later; versions before 1.13 may report it as experimental (1.11 does) with a compiler warning.
