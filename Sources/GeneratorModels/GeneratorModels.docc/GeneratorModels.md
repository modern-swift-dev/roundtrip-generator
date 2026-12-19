# ``GeneratorModels``

Describe REST API packages, modules, operations, parameters, and shared payload types.

## Overview

`GeneratorModels` is the public schema consumed by the Swift, Vapor, Kotlin Multiplatform, Android, Spring Boot, TypeScript, and OpenAPI generators. Start with an ``ApiPackage``. A package contains ``ApiModule`` values, modules contain ``ApiService`` values, and definitions contain ``ApiOperation`` values.

Reusable payload models are represented by ``ApiTypeSchema``. Request and response shapes are attached to operations with ``ApiRequestBody`` and ``ApiResponseBody``. Parameters use ``ApiParameter`` and can live in the path, query string, header, or cookie.

```swift
let user = ApiTypeSchema.object(
    typeName: "User",
    properties: [
        .string("name"),
        .string("email").optional
    ]
)

let definition = ApiService(
    name: "User",
    operations: [
        .get(
            name: "get",
            path: .relative("/users/{user_id}"),
            parameters: [.path("user_id", .int64())],
            response: user.asRef
        )
    ],
    references: [user]
)
```

Collection closures use ``ApiCollectionBuilder`` and support reusable arrays, conditionals, and loops. Existing array initializers remain available. Package reference and import collections default to empty; `output(to:)` creates a copy for another destination while preserving model identities.

Register generated types in a definition, module, or package's `references`. Use `commonReferences` for types supplied by another package. `.asRef` points to the same model value; it does not register the declaration. Construct shared models once and reuse them.

URL properties are required by default like other property helpers. Use `.optional` for nullable URLs. The generator has no field-selection query helpers; `.unpublished` independently controls whether a model property is emitted.

Use `.omittable` when a property may be absent on the wire but an explicit `null` is invalid. `.optional` continues to allow both omission and `null`.

An operation can respond with an event stream of server-sent events. Pass `events:` to the `.get`, `.post`, `.put`, `.patch` or `.delete` helpers, or use ``ApiResponseBody/eventStream(_:)`` directly. Each ``ApiStreamEvent`` has a wire name, an optional mapped name for generated code and an optional data schema. Acceptable statuses default to `200`.

```swift
.post(
    name: "generate",
    path: .relative("/completions"),
    request: prompt.asRef,
    events: .eventStream {
        ApiStreamEvent("delta", delta.asRef)
        ApiStreamEvent("tool_call", toolCall.asRef, propertyName: "toolCall")
        ApiStreamEvent("heartbeat")
    }
)
```

Generators validate event streams with `validateEventStreams()` and report broken rules as ``ApiEventStreamError``. A generator that cannot generate event streams yet fails with ``ApiEventStreamError/unsupported(operationName:target:)`` and writes nothing.

## Topics

### Collection Builders

- ``ApiCollectionBuilder``

### Package Structure

- ``ApiPackage``
- ``ApiModule``
- ``ApiService``
- ``ApiImport``

### Operations

- ``ApiOperation``
- ``HttpMethod``
- ``ApiOperationPath``
- ``ApiAuthorizationHeaderPolicy``
- ``ApiParameter``
- ``ApiRequestBody``
- ``ApiResponseBody``
- ``ApiEventStream``
- ``ApiStreamEvent``

### Data Types

- ``ApiTypeSchema``
- ``ApiModelProperty``
- ``ApiEnumCase``
- ``ApiEnumAssociatedValue``
- ``ApiTypeNameResolver``

### REST Resource Shorthand

- ``ApiRestResourceGroup``
- ``ApiRestResource``

### Validation

- ``ApiValidationError``
- ``ApiEventStreamError``
- ``ApiEventStreamViolation``
- ``ApiGenerationTarget``
