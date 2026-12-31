---
title: "The parts of a contract"
description: "What packages, modules, services, operations, types, and parameters are, and how to write them."
group: Learn
order: 1
---

# The parts of a contract

A contract is a value of type `ApiPackage` that you build in Swift. Every target reads the same contract.

| Part | What it is |
| --- | --- |
| `ApiPackage` | The whole contract: modules, shared types, the output directory, and generation flags. |
| `ApiModule` | A group of services, with the models that they share. Its name is part of directories and generated type names. |
| `ApiService` | The operations of one API surface, usually close to one backend service or controller. Its name is part of file and type names. |
| `ApiOperation` | One endpoint: its name, method, path, security, parameters, request, response, and accepted statuses. |
| `ApiTypeSchema` | The type of a payload: an object, array, enum, dictionary, file, dynamic object, or a reference to another type. |
| `ApiParameter` | A value in the path, query, headers, or cookies. |

## A complete contract

```swift
import Foundation
import GeneratorModels

let user = ApiTypeSchema.object("User") {
    ApiModelProperty.string("name")
    ApiModelProperty.string("email").optional
}

let createUser = ApiTypeSchema.object(
    typeName: "CreateUserRequest",
    properties: [
        .string("name"),
        .string("email")
    ]
)

let users = ApiService(
    name: "Users",
    operations: [
        .get(
            name: "get",
            path: .relative("/users/{user_id}"),
            security: .secured,
            parameters: [
                .path("user_id", .int64(), propertyName: "userId")
            ],
            response: user.asRef
        ),
        .post(
            name: "create",
            path: .relative("/users"),
            security: .secured,
            request: createUser.asRef,
            response: user.asRef,
            acceptableStatuses: [200, 201]
        )
    ],
    references: [
        user,
        createUser
    ]
)

let package = ApiPackage(
    name: "Example",
    targetDirUrl: URL(fileURLWithPath: "Generated"),
    modules: [
        ApiModule(name: "Admin", definitions: [users])
    ]
)
```

`references` lists the models that a service declares. [Model ownership and references](/docs/roundtrip-generator/documentation/models/) explains where to declare a model.

## Parameters

A parameter has the name that is sent, such as `user_id`, and can have another name in generated code, such as `userId`. It can be optional, and some types can have a default.

An immutable parameter is set once, when the request is created. In the Swift client, an immutable parameter with a default is a constant that is always sent and cannot be set.

## Security

`ApiAuthorizationHeaderPolicy` says whether an operation needs an `Authorization` header:

- `.secured`: the header is required. This is the default of operations that you write yourself.
- `.optional`: the operation also works without it.
- `.unsecured`: the operation has no such parameter. This is the default of [REST resources](/docs/roundtrip-generator/documentation/rest-resources/).

The clients add the header from the key provider that you give them. The servers call [your own security code](/docs/roundtrip-generator/documentation/vapor-server/#check-credentials).

<!-- separate example -->

## Lists and closures

Every list in a contract can be an array or a closure. A closure accepts single values, arrays, `if` and `else`, and `for` loops, and keeps the order:

```swift
import Foundation
import GeneratorModels

let auditProperties: [ApiModelProperty] = [.date("created_at")]
let includeAudit = true

let project = ApiTypeSchema.object("Project") {
    .string("name")
    if includeAudit {
        auditProperties
    }
}

let projects = ApiService(name: "Projects", references: [project]) {
    .get(name: "list", path: .relative("/projects"), response: .array(project.asRef))
}

let module = ApiModule(name: "Admin") {
    projects
}

let package = ApiPackage(name: "Example", targetDirUrl: URL(fileURLWithPath: "Generated")) {
    module
}
```

`ApiRestResourceGroup` accepts a closure of resources too. A closure only accepts values of its own type, so a property can't appear among operations by mistake.

In a closure, write the type in front of values that follow each other, such as `ApiModelProperty.string("name")`. Swift reads two lines that both start with a dot as one expression. In an array, `.string("name")` is always enough.

## Imports

The Swift client imports `Foundation`, `RoundTrip`, and `RoundTripREST` by itself. If its code needs another module, add it to `imports` of the package, or to `extraImports` of the only operation that needs it.
