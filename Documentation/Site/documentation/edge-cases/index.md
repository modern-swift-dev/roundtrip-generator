---
title: "Edge cases and refused contracts"
description: "Contracts that a generator refuses, why it does, and what to write instead."
group: Reference
order: 4
---

# Edge cases and refused contracts

A generator refuses a contract that it can't turn into working code. It throws an error that names the operation, model, or property, and writes nothing. This page lists these contracts, and the unusual ones that work.

## Refused by every generator

`ApiPackage.validateContract()` has the rules that hold for every target. Each generator calls it, and you can call it yourself. It throws an `ApiValidationError`. The rules also cover operations that a server skips because of their absolute URL.

| Contract | What to do |
| --- | --- |
| Two operations, properties, parameters, or enum values with one name in the same place | Rename one |
| [Two operations with one route](/docs/roundtrip-generator/documentation/paths/#two-operations-with-one-route) | Change the method or the path |
| A [path](/docs/roundtrip-generator/documentation/paths/#paths-that-are-refused) with `?`, `#`, an empty segment, `.`, `..`, control characters, or adjacent placeholders | Declare a query parameter, or change the path |
| A placeholder without a path parameter, or the other way around | Give both the same name |
| A header name that HTTP does not allow, such as `X Trace:Id` | Change the name |
| [Statuses that contradict each other](/docs/roundtrip-generator/documentation/statuses-and-errors/#statuses-that-contradict-each-other) | List each status once |
| A `GET` with a request body | Use another method, or query parameters |
| A JSON response without a type, `.json(nil)` | Use `.none` |
| A [reference](/docs/roundtrip-generator/documentation/models/) to a model that nothing declares | Add the model to `references`, or use `strict: false` |
| A [reference by name](/docs/roundtrip-generator/documentation/models/#refer-to-a-model-by-name) that fits several models | Use `.asRef` |
| A case or variant named `garbage` in a type that tolerates [unknown values](/docs/roundtrip-generator/documentation/unknown-values/) | Rename it, or pass `supportGarbage: false` |
| A fixed boolean on a property that is not a boolean | Change the type of the property |
| [Multipart options](/docs/roundtrip-generator/documentation/uploads/#send-a-form) for a part that does not exist, or a maximum below 1 | Correct the name or the number |

## Refused by some generators

These contracts work in the other targets. Rename or change the part that the error names, or [leave the operation out](/docs/roundtrip-generator/documentation/internal-operations/) of the target.

| Contract | Refused by |
| --- | --- |
| A [placeholder in a part of a segment](/docs/roundtrip-generator/documentation/paths/#placeholders), such as `/files/{name}.json` | Vapor |
| A message channel and a `GET` with one path | Vapor, OpenAPI |
| A [model that contains itself](/docs/roundtrip-generator/documentation/models/#models-that-refer-to-themselves) without an array or a map in between | Swift client, Vapor |
| A [class model](/docs/roundtrip-generator/documentation/models/#equatable-hashable-and-class-models) in an event or a message | Swift client, Vapor |
| A class model in a response | Swift client |
| A model that is `Equatable` or `Hashable` with a property that is not | Swift client, Vapor |
| A typed response with a status that has no body, such as `204` | Kotlin Multiplatform, Android, TypeScript |
| An integer default that a JavaScript `number` can't hold exactly | TypeScript |
| Data of a message, or a public error, with [a type that the contract does not declare](/docs/roundtrip-generator/documentation/express-data/#types-that-the-contract-does-not-declare) | Express |
| A type of an [internal module](/docs/roundtrip-generator/documentation/internal-operations/) in a public operation | OpenAPI |
| Two types that would be [one component](/docs/roundtrip-generator/documentation/openapi-document/#names-in-the-document) | OpenAPI |
| Types or operations whose [names](/docs/roundtrip-generator/documentation/type-names/) clash in generated code | The targets where they clash |

## Unusual contracts that work

- Models named like common types, such as `Task`, `Date`, `List`, or `Request`. See [Names in generated code](/docs/roundtrip-generator/documentation/type-names/).
- Paths with spaces, `é`, `*`, `:`, or parentheses. See [Paths and routes](/docs/roundtrip-generator/documentation/paths/#text-in-a-path).
- Requests and responses that are a single value, a list, or a dictionary instead of an object.
- Integers up to the limits of 64 bits. See [Values on the wire](/docs/roundtrip-generator/documentation/values-on-the-wire/#integers).
- Properties and parameters named like keywords, such as `class` or `default`.

## How they are tested

The repository has a small contract for each of these cases. A command generates every one for every target, compiles the result, and checks that a refusal has the expected message. CI runs it for each pull request. If you find a contract that does not generate or compile, [open an issue](https://github.com/modern-swift-dev/roundtrip-generator/issues) with it. [Edge-case contracts](https://github.com/modern-swift-dev/roundtrip-generator/blob/main/docs/edge-cases.md) shows how to run the command and add a case.
