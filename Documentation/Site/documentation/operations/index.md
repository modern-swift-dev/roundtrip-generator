---
title: "Describe an operation"
description: "Declare the method, path, parameters, request, and response of one endpoint."
group: Guides
order: 1
---

# Describe an operation

An operation is one endpoint. For an endpoint that creates, reads, or lists a resource in the usual way, start with [Generate CRUD operations for a resource](/docs/roundtrip-generator/documentation/rest-resources/). Describe every other one yourself.

The examples on this page use these types:

```swift
import GeneratorModels

let message = ApiTypeSchema.object("Message") {
    ApiModelProperty.string("subject")
    ApiModelProperty.string("text")
}

let messagePage = ApiTypeSchema.object("MessageList") {
    ApiModelProperty.array("messages", of: message.asRef)
}
```

## Choose a method

There is a function for each common method: `get`, `post`, `postMultipart`, `patch`, `put`, and `delete`. It takes the name of the operation, a path, and what the operation sends and returns:

```swift
let send = ApiOperation.post(
    name: "send",
    path: .relative("/messages"),
    request: message.asRef,
    response: message.asRef
)
```

An operation is `.secured` unless you pass another `security`.

A `GET` can't have a request body, because OkHttp, `URLSession`, and `fetch` all refuse to send it. Use another method, or query parameters.

## Add parameters

```swift
let search = ApiOperation.get(
    name: "search",
    path: .relative("/mailboxes/{mailbox_id}/messages"),
    parameters: [
        .path("mailbox_id", .int64(), propertyName: "mailboxId"),
        .query("text", .string()).optional,
        .query("limit", .int32(20)),
        .header("X-Trace-Id", .string(), propertyName: "traceId").optional
    ],
    response: messagePage.asRef
)
```

Every placeholder in the path needs a path parameter with the same name. `propertyName` is the name in generated code. [Values on the wire](/docs/roundtrip-generator/documentation/values-on-the-wire/) says how each type is written.

## Choose a kind of path

- `.relative("/users/{user_id}")` is a path below the base URL of the client. The client fills in the placeholders.
- `.absolute(...)` is a whole URL, for an operation on another server.
- `.runtime` has no path in the contract. The caller passes the URL with each request.

The generated servers have no route for an absolute or runtime path. [Paths and routes](/docs/roundtrip-generator/documentation/paths/) has the rules for special characters, placeholders, and two operations that share a path.

## Accept other statuses

An operation accepts status `200` unless you pass `acceptableStatuses`. `post` and `postMultipart` also accept `201` and `204`, and `delete` accepts `204` and `205`. With a typed response, these defaults leave out `204` and `205`, which have no body. The Kotlin and TypeScript clients refuse a typed response with such a status when you list it yourself.

[Describe statuses and errors](/docs/roundtrip-generator/documentation/statuses-and-errors/) shows how to give a status its own body.

## See also

- [Send files, forms, and binary data](/docs/roundtrip-generator/documentation/uploads/)
- [Stream events from a server](/docs/roundtrip-generator/documentation/event-streams/)
- [Exchange messages over a WebSocket](/docs/roundtrip-generator/documentation/message-channels/)
