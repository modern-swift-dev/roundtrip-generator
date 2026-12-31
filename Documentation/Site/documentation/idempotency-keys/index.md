---
title: "Make retries safe with idempotency keys"
description: "Require a key on operations that must only happen once, and handle it in the server."
group: Guides
order: 19
---

# Make retries safe with idempotency keys

When a request fails, a client often can't tell whether the server handled it. A second attempt could then create a second order. With an idempotency key, it can't. The client sends one key with every attempt, in the `Idempotency-Key` header. The server stores the key with its first response, and answers every repeat with that response.

Mark operations that create something, or that must only happen once, with `.idempotent()`:

```swift
import GeneratorModels

let message = ApiTypeSchema.object("Notification") { .string("text") }
let projectId = ApiParameter.path("project_id", .int64())

let archive = ApiOperation.post(name: "archive", path: .relative("/projects/{project_id}/archive"), parameters: [projectId], request: nil)
    .idempotent()          // The key is required.

let notify = ApiOperation.post(name: "notify", path: .relative("/notifications"), request: message.asRef)
    .idempotent(.optional) // The key can be left out.
```

The key is the header parameter `ApiParameter.predefined.idempotencyKey`. It is a string, and is called `idempotencyKey` in generated code. Marking an operation again replaces its key.

## In the clients

Every client takes `idempotencyKey` as a parameter of the request, and sends exactly what you give it. Make a key once for each thing that the user wants to do, and use it for every attempt, also when you replay requests from an offline queue.

## In the servers

- Spring Boot passes the key to the service as `idempotencyKey` on the generated request type. A request without a required key is answered 400 before the service is called. Storing keys and replaying responses is the service's job.
- Vapor passes the key to the service the same way and answers 400 to a request without a required key before the service is called.
- The Express backend passes the key to the handler as `input.idempotencyKey`. A request without a required key fails input validation with `GeneratedValidationError` (phase `input`) before the handler is called; the application's error middleware chooses the response, typically 400.

Generated code does not store keys or replay responses. That is the job of your service.

The OpenAPI document lists the header on the operation.
