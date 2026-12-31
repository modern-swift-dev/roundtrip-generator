---
title: "Model ownership and references"
description: "Where to declare a model, how to refer to it, and what to do with recursive, comparable, and class models."
group: Learn
order: 2
---

# Model ownership and references

A model has one declaration, and everything else refers to it. Create the model once. Then use the same value to declare it and to make references with `asRef`:

```swift
import Foundation
import GeneratorModels

let user = ApiTypeSchema.object("User") { .string("name") }
let users = ApiService(name: "Users", references: [user]) {
    .get(name: "get", path: .relative("/users"), response: user.asRef)
}
```

## Choose who owns a model

Choose the owner based on where the model is used:

| Declaration | Ownership |
| --- | --- |
| `ApiService(references:)` | Generated for that service definition |
| `ApiModule(references:)` | Generated once for that module |
| `ApiPackage(references:)` | Generated at the package root |
| `ApiPackage(commonReferences:)` | Supplied by another package; not generated here |
| `ApiPackage(referencedModules:)` | Modules supplied by parent packages |

`asRef` refers to a declaration, but does not make one. A second object named `User` is another model, even when its properties are the same. Every generator refuses a reference to a model that is in none of these lists, unless a [type mapping](/docs/roundtrip-generator/documentation/type-mappings/) replaces it. The error names the missing model, and the model and property or the operation that uses it. If another model has the same name, the error says so.

An enum or object that only one place uses needs no declaration. You can write it where you use it.

## Refer to a model by name

`.reference(typeName: "User")` refers to a model by its name alone. Exactly one model in the whole contract can then have that name, whichever module or service uses it, and models that are written inside others count too. Every generator refuses a name that several models have. Prefer `asRef`, which always stands for its own model.

For a type that the contract does not declare, such as one of your application, write `.reference(typeName: "ExternalUser", strict: false)`. Then add the import or the [type mapping](/docs/roundtrip-generator/documentation/type-mappings/) that the target needs.

## Models that refer to themselves

A model that refers to itself cannot use its own `.asRef`. Give it an identifier, and refer to that:

```swift
let categoryID = UUID()
let category = ApiTypeSchema.object(typeName: "Category", properties: [
    .string("name"),
    .array("children", of: .reference(typeName: "Category", uuid: categoryID))
], uuid: categoryID)
```

Two models that refer to each other work the same way: one of them refers to the identifier of the other. A reference with an identifier always stands for the model with that identifier, even when another model has the same name.

A Swift struct or enum can't contain a value of its own type. The Swift client and Vapor refuse a model that leads back to itself without an array or a map in between, such as a `Page` with an optional `parent` page. The error lists the properties of the cycle. Put one of them in an array or a map, or make one of the models a class with `isValueType: false`. The other targets generate such models.

## Equatable, Hashable, and class models

This applies to the Swift client and Vapor.

A model is `Equatable` or `Hashable` when it has that protocol (`protocols: ["Hashable"]`) or a property with the flag `equatable` or `hashable`:

- With flagged properties, only those count. A property flagged `hashable` also counts for equality. If no property is flagged `hashable`, a `Hashable` model is hashed by the ones flagged `equatable`.
- Without flagged properties, every property of the model counts.
- A class model (`isValueType: false`) without flagged properties is equal to itself only.

The type of each property that counts must have the same protocol, or generation fails with an error that names the property. A dynamic object has both protocols when all its payloads and extra properties do.

A class model is not `Sendable`. It can be a request body in both targets, and a JSON response in Vapor. The Swift client refuses it in responses, and both refuse it in events and channel messages. If your code shares its instances safely, give it the protocol `@unchecked Sendable`, and it works everywhere. The plain protocol `Sendable` is refused, because the properties of the class can change.
