---
title: "Replace a generated type with your own"
description: "Use a type of your project, or a type the contract does not declare, in generated code."
group: Guides
order: 22
---

# Replace a generated type with your own

A type mapping tells a generator which type of the target stands for a type in the contract. The options of the Kotlin Multiplatform, Android, Spring Boot, and TypeScript client generators have a `mapping` function. It adds one mapping, or replaces the one with the same `apiTypeName`, and keeps the others:

```swift
import TypeScriptApiGenerator

let options = TypeScriptGeneratorOptions()
    .mapping(.init(
        apiTypeName: "ExternalUser",
        typeScriptType: "ExternalUser",
        imports: ["import type { ExternalUser } from \"domain-models\";"]
    ))
```

If you pass `typeMappings:` to the initializer, you replace the whole list, defaults included. Prefer `mapping`.

## Refer to a type that the contract does not declare

Write `.reference(typeName: "ExternalUser", strict: false)`. Without `strict: false`, a reference stands for a model of the contract, and the generator refuses one that does not exist. Then add the type mapping, or the import, that the target needs.

In Express, such a type needs [a schema](/docs/roundtrip-generator/documentation/express-data/#types-that-the-contract-does-not-declare) instead of a mapping.

## Mapped types in the TypeScript client

In the TypeScript client, a mapped type can be used everywhere: as a request, a response, a parameter, a stream event, a channel message, or inside a model or a list. The client generates no model for it, even when the contract declares one, and passes its values on as they are in the JSON: what you receive is the parsed JSON, and what you send is written with `JSON.stringify`, including the `toJSON()` of a class. Each generated file gets the `imports` of the mapped types it uses, so write their paths relative to `sourceDirectory`. The type can be any TypeScript type, such as `string | number`.

## Default mappings

The default mappings are for the runtime's `DateInterval`, `LocalizedData`, `PagedResults` and `PatchableValue`. A model that your contract declares with one of these names is used instead. The TypeScript client and Express refuse a contract that uses both a model named `PagedResults` and paged results.
