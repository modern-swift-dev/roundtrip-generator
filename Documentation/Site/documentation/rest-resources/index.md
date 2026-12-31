---
title: "Generate CRUD operations for a resource"
description: "Declare a resource once to get its create, read, update, patch, delete, and list operations."
group: Guides
order: 2
---

# Generate CRUD operations for a resource

`ApiRestResource` declares the usual operations of a resource, and the models that they need. Use it instead of [writing each operation](/docs/roundtrip-generator/documentation/operations/) when an endpoint follows the REST conventions.

```swift
import GeneratorModels

let project = ApiTypeSchema.object(
    typeName: "Project",
    properties: [
        .string("name"),
        .string("description").optional
    ]
)

let adminModule = ApiRestResourceGroup(
    name: "Admin",
    resources: [
        ApiRestResource(
            dataType: project,
            metadataProperties: [
                .date("createdAt"),
                .date("updatedAt")
            ]
        )
    ]
)
.module()
```

This declares six operations:

| Request | Operation |
| --- | --- |
| `POST /project` | Create |
| `PUT /project/{project_id}` | Update |
| `PATCH /project/{project_id}` | Patch |
| `DELETE /project/{project_id}` | Delete |
| `GET /project/{project_id}` | Get |
| `GET /project` | List |

A group without a `name` generates an unnamed module. Its services are not nested under a module name, and `ApiModules` of the Swift client offers them as `module`.

<!-- separate example -->

## Change the conventions

Set the identifier, the operations, the path, and the security in the same declaration:

```swift
import GeneratorModels

let user = ApiTypeSchema.object("User") { .string("name") }

let users = ApiRestResource(
    dataType: user,
    identifier: .uuid("id", pathParameterName: "user_id"),
    operationTypes: .readOnly,
    path: "/users",
    security: .secured
)
```

- **`identifier`** sets the type of both the model property and the path parameter. Generated code calls the property `id`. A UUID identifier is a UUID in the model and a string in the path.
- **`operationTypes`** is `.crud`, `.readOnly` (get and list), or a list such as `[.create, .retrieve]`. Use `.list(pagination: .array)` or `.list(pagination: .pagedResults)` to choose how a list answers.
- **`path`** also applies when resources are nested. It does not change the names of models and types.
- **`security`** is `.unsecured` unless you set it.
- **`metadataProperties`** are properties that only the server sets, such as dates. There are none by default.

### Name the identifier

To give the identifier another name than `id`, pass `identifierProperty: .int64("project_id", propertyName: "projectId")` and its `identifierPathParamType` instead of `identifier`. The Swift client and Vapor models are then `Identifiable` by that property, unless the model has an `id` of its own. The Kotlin models implement `Identifiable` only by a property called `id`.

## Read a list page by page

A paged list returns `PagedResults` of the resource with its identifier. A list that is not paged returns an array of them.

The Swift and Kotlin clients also generate a next-page call for each operation that returns `PagedResults`. They resolve the page's `next` value against the base URL, so `/v1/project?page=2` and `project?page=2` both work. They send the operation's headers and cookies, `Authorization` included, and the default headers only when `next` stays on the scheme, host and port of the base URL.

## Patch only what changes

A patch sends only what changes. A field that did not change is left out, a deleted one is `null`, and a modified one is its plain value. The clients wrap each field of the generated `Patched…` model in a `PatchableValue` with those states. In TypeScript, you can also leave out an optional field that did not change:

```ts
await api.adminModule.projectApi.patch({
    projectId: 1,
    body: {
        name: { state: "modified", value: "Apollo" },
        description: { state: "modified", value: null }
    }
});
```

Servers and OpenAPI refuse a body that breaks the rules of a property: a `boolLiteral` only takes its fixed value, in every model, and an `.omittable` property of a `Patched…` model is never `null`. The value of any other property may be `null`, also of a required one, and the handler decides what that means.

The patch model only exists for a resource with a patch operation. It can use the enums and objects that the model of the resource declares inline, such as `Project.Status` in Swift and Kotlin.

## Add operations of your own

Pass other operations as `subOperations`. They are under the path of the resource's identifier, unless they have an absolute or runtime path, which inherits no path parameters. They keep all their own settings, such as security, `.backendOnly()`, public errors, and multipart options.

## Use a model from elsewhere

If the model is already declared, for example in the `references` of the group or the package, pass `dataType: project.asRef`. The resource then only declares its identified, patched, and `Id…` types.

## Use a dynamic object

The model of a resource can also be a dynamic object. Its identified form is another dynamic object with the same variants, whose extra properties start with the identifier and end with the metadata properties. For a `Shape` with the type in `kind` and the payload in `size`, `GET /shape/1` returns:

```json
{ "id": 1, "kind": "circle", "size": { "radius": 2.5 } }
```

A dynamic object has no patched form: `PATCH` takes a whole one, like `POST` and `PUT`. Every server checks it like any other body, including the fixed value of a `boolLiteral`.
