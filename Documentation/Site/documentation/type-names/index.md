---
title: "Names in generated code"
description: "Which names stay as they are, which change, and which names a generator refuses."
group: Reference
order: 3
---

# Names in generated code

Types and operations keep the names of the contract wherever that is possible. This page lists what happens to names that a language, a library, or generated code already uses.

## Swift and Vapor

Models keep the names of the contract, also when Swift, Foundation, RoundTrip or Vapor has a type of the same name, such as `Task`, `Error`, `Data`, `Date` or `Request`. The generated code then writes the other type with its module, such as `Foundation.Date`. In your own code, do the same: a file that uses such a model and the other type needs `Foundation.Date` or `Vapor.Request`.

A package, a module and a service can each have a type of the same name, and an operation uses the one it refers to. Types of a module or service are written with their path, such as `ShopItemsApi.Address`. A package-level type that another one hides also gets a type alias with the prefix `Package`: `PackageAddress` is the package's `Address`.

Generation fails with an error that names the type in the few cases that cannot work:

- Two declarations get the same name. Examples are an inline request body named `Request` in the Swift client, which nests a `Request` in every operation; a package-level type named like one of the generated runtime, such as `PagedResults` in Vapor; and a module `ShopItems` next to a service `Items` of the module `Shop`.
- A package-level type hides a type that has no name with a module on every platform, such as `URLRequest`, which is in another module on Linux.

A parameter can't have the name of something that the generated request type already has. Generation fails and names it.

## Kotlin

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

[Names that Swift sees](/docs/roundtrip-generator/documentation/kotlin-multiplatform-client/#names-that-swift-sees) is about the names of a Kotlin Multiplatform client in an iOS app.

## TypeScript and Express

A property or parameter keeps its name, also when it is a keyword such as `class`, `default`, or `in`. Models can be named like a built-in type, such as `Date`, `Record`, or `Promise`: `Models.Date` is the model, and generated files write `globalThis.Date` for the built-in type. The variants of a dynamic object have the members `objectType` and `payload`, so an extra property with one of these names becomes `objectType_` or `payload_`.

- **TypeScript client:** the package exports every generated file, so a name can only be exported once. [Names in the package](/docs/roundtrip-generator/documentation/typescript-client/#names-in-the-package) has the exceptions.
- **Express:** a model can have a name that `routes.ts` or `runtime.ts` exports, such as `AdminUsersCreateInput` or `StreamMessage`. `index.ts` then exports the model. Import the other type from its own file.
- **Types with one name in Express:** the generator puts the name of the module in front of both, and the name of the service if that is not enough, such as `CatalogItemsSummary` and `CatalogStoresSummary`. A type of the package keeps its name. A clash that remains is refused, such as two inline types in one model.
- **Refused in Express:** a model named `PagedResults` in a contract that also has paged results, and two operations whose joined names are the same, such as `groupsList` of the service `User` and `list` of the service `UserGroups`.

## OpenAPI

See [Names in the document](/docs/roundtrip-generator/documentation/openapi-document/#names-in-the-document).

## Names that differ only in case

A generator that writes one file for each type or operation refuses names whose files differ only in case, such as `UserId` and `UserID`. On macOS and Windows, both would be the same file. It refuses them on every platform. If you rename `UserId` to `UserID`, the new file replaces the old one.

The TypeScript and OpenAPI generators accept such names, because they do not write a file for each type or operation.
