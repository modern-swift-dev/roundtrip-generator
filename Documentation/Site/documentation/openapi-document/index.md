---
title: "Generate an OpenAPI document"
description: "Write a YAML file that describes the API for documentation, reviews, and other tools."
group: Guides
order: 13
---

# Generate an OpenAPI document

The document describes the API for people and tools that do not use the contract, such as reviewers, documentation sites, and other code generators.

```swift
import Foundation
import GeneratorModels
import OpenApiYamlGenerator

let status = ApiService(name: "Status", operations: [
    .get(name: "get", path: .relative("/status"))
])
let package = ApiPackage(
    name: "Example",
    targetDirUrl: URL(fileURLWithPath: "../openapi"),
    modules: [ApiModule(name: "Meta", definitions: [status])]
)

try OpenApiYamlPackageGenerator(
    package: package,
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

The document declares `openapi: 3.2.0`. Check that your tools support this version.

## Runtime dependencies

None. The output is one YAML file. The [sample](/docs/roundtrip-generator/documentation/repository-samples/) checks and renders it with [Redocly CLI](https://redocly.com/docs/cli), 2.87.0 or later:

```sh
redocly lint --extends spec generated/openapi/openapi.yaml
redocly build-docs generated/openapi/openapi.yaml --output generated/openapi/index.html
```

## Names in the document

- **Types.** Every declared type is one component with its name, whichever module declares it. Component names only allow ASCII letters, digits, `.`, `-`, and `_`. `Café` is the component `Cafe`, and a letter without an ASCII base becomes its code point, such as `U65E5`. Two types that would be the same component are refused, with an error that names both. That includes a model named like a component that the generator makes, such as `PagedResultsUser`. Declaring one schema twice is fine.
- **Operations.** An `operationId` has the names of the module, service, and operation, such as `ShopOrdersList`. Only where two operations would have the same one, both get `_` between the names: `Shop_Order_ItemList` and `Shop_OrderItem_List`.
- **Messages.** Each message of a [message channel](/docs/roundtrip-generator/documentation/message-channels/) is a component, named after the channel, the direction, and the message.
- **Paths.** OpenAPI does not allow two paths that only name their placeholders differently. Operations such as `GET /users/{id}` and `DELETE /users/{user_id}` are therefore under one path, with the placeholder names of the operation that is declared first.

## Schemas

Schemas describe the JSON that the generated servers send and accept:

- `PagedResults` is an object with `results`, `next` and `count`, and `LocalizedData` one with `values`. Each use is a component named after its content, such as `PagedResultsUser` or `LocalizedDataString`.
- Integers have their format, such as `uint32`, and those below 64 bits their `minimum` and `maximum`.
- An initial value is the `default` of the property that has it. That of an enum is the value in JSON, not the case name. The body of a `PATCH` has no defaults, because a field left out stays as it is.
- Each variant of a dynamic object is a component of its own, named after the object, the variant and `Variant`, such as `NotificationEnvelopeEmailVariant`. The object is a `oneOf` over them, with a `discriminator` that maps each value to its variant. A variant merged into its object with `objectDataPropertyName: "__self__"` is an `allOf` of its payload and the object's own properties.

An array in the query or a cookie has `style: form` and `explode: false`. This is the single value with commas (`?status=active,paused`) that every generated client sends and every generated server reads.

## Security

A secured operation refers to the `apiKey` security scheme, which describes the `Authorization` header. The header is not in the list of parameters.

## Event streams

An [event stream](/docs/roundtrip-generator/documentation/event-streams/) has `text/event-stream` content for each accepted status, with an `itemSchema`. That is a `oneOf` over the events. Each event fixes `event` to its name. If it has data, `data` is a JSON string (`contentMediaType: application/json`) whose `contentSchema` refers to the schema of the event. A resumable operation also documents the `id` of an event and an optional `Last-Event-ID` request header. Public errors keep their JSON responses.

## Leave operations out

To keep an operation out of the document, see [Hide operations from clients or documentation](/docs/roundtrip-generator/documentation/internal-operations/).
