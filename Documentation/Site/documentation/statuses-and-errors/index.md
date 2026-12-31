---
title: "Describe statuses and errors"
description: "Give a status its own body and headers, and declare the errors that callers can expect."
group: Guides
order: 18
---

# Describe statuses and errors

An operation has one response, which every acceptable status returns. Two settings describe the statuses that differ:

```swift
import GeneratorModels

let report = ApiTypeSchema.object("Report") { .string("title") }
let progress = ApiTypeSchema.object("Progress") { .int32("percent") }
let conflict = ApiTypeSchema.object("Conflict") { .string("reason") }

let read = ApiOperation.get(
    name: "read",
    path: .relative("/reports/{id}"),
    security: .unsecured,
    parameters: [.path("id", .string())],
    response: report.asRef,
    acceptableStatuses: [200, 202],
    publicErrors: [.init(status: 409, response: .json(conflict.asRef))]
)
.withSuccessResponse(status: 202, response: .json(progress.asRef), requiredHeaders: ["Retry-After"])
```

`withSuccessResponse` gives an acceptable status its own body and the response headers it must have. `publicErrors` declares error statuses and their bodies. Only two targets use these settings:

| Target | `withSuccessResponse` | `publicErrors` |
| --- | --- | --- |
| Express | The handler returns the status with `generatedResponse(value, { status, headers })`. The server checks and encodes that status's body, and fails when a required header is missing. | The handler returns the error in the same way, or [`mapError`](/docs/roundtrip-generator/documentation/express-server/#turn-errors-into-responses) maps a thrown error to it. |
| OpenAPI | Documents the body and the headers of the status. | Documents the status and its body. |
| Vapor and Spring Boot | Ignored: a service returns the operation's response with every acceptable status. | Ignored: a service cannot return a status that is not acceptable, and the application turns thrown errors into responses. |
| Swift, Kotlin Multiplatform, Android and TypeScript clients | Ignored: every acceptable status is read as the operation's response, so a status with another body makes the call fail or return the wrong value. | Ignored: the call fails as for any other status that is not acceptable, and the error has the raw response. |

In Express, one `output` [schema](/docs/roundtrip-generator/documentation/express-data/#add-your-own-checks-and-types) receives the values of all successful statuses with a JSON body, so it must accept each of them, for example with `z.union`.

Only `withSuccessResponse` and `publicErrors` differ between targets. Every target uses the accepted statuses themselves.

## Statuses that contradict each other

Every generator refuses statuses that contradict each other:

- a status outside 100 to 599, or a public error outside 400 to 599
- the same status twice among the acceptable and client-only statuses, or among the public errors
- a status that is both acceptable and a public error
- `withSuccessResponse` for a status that is not in `acceptableStatuses`, or twice for the same status
- a required header that is repeated, also in another case, or whose name HTTP does not allow

## Accept a status in the clients only

A client can accept a status that the contract does not promise, for example one from a proxy. `withClientOnlyAcceptableStatuses` adds it to the clients, and to no server or document. The Kotlin and TypeScript generators refuse one without a body, such as `204`, when the response has a type.
