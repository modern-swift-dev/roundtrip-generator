---
title: "Generate a Vapor server"
description: "Write routes, models, and service protocols for Vapor, and implement the services yourself."
group: Guides
order: 8
---

# Generate a Vapor server

The generator writes the routes, controllers, and models, and a protocol for each service. You implement the protocols.

```swift
import Foundation
import GeneratorModels
import SwiftVaporGenerator

let status = ApiService(name: "Status", operations: [
    .get(name: "get", path: .relative("/status"))
])
let package = ApiPackage(
    name: "Example",
    targetDirUrl: URL(fileURLWithPath: "../vapor-server"),
    modules: [ApiModule(name: "Meta", definitions: [status])]
)

try SwiftVaporApiPackageGenerator(
    package: package,
    options: SwiftVaporGeneratorOptions(
        appName: "ExampleApi",
        moduleName: "App",
        generatePackage: true,
        generateRunTarget: true,
        generateDockerfile: true
    )
).write()
```

Without options, this writes a Swift package with an `App` target, a `Run` executable, and a Dockerfile.

## Runtime dependencies

The generated code needs [Vapor](https://vapor.codes) 4, and nothing else. The generated `Package.swift` declares it, and `SwiftVaporGeneratorOptions(vaporVersion:)` sets the oldest version it accepts. In a project of your own, add `Vapor` to the target that holds the generated files.

## Add routes to an existing project

Start with `SwiftVaporGeneratorOptions.existingProject(moduleName: "App")`. It writes no project files, not even `configure.swift`. Then call the generated `routes` function from your own configuration, as [below](#check-credentials).

To get only some of the project files, use the other options:

- Set `targetDirUrl` to the root of the Vapor project only if generated project files are fine there.
- Pass `generatePackage: false`, `generateRunTarget: false`, or `generateDockerfile: false` for the files that you own.
- Keep your services apart from the generated protocols and controllers.

<!-- separate example -->

## Implement a service

The examples below use the server of the [sample contract](/docs/roundtrip-generator/documentation/repository-samples/), in its module `App`. Each operation is a function that takes a request and returns a response:

```swift
import App
import Vapor

struct Products: V2CatalogProductsService {
    func listCategories(_ request: V2CatalogProductsListCategoriesOperationRequest) async throws -> GeneratedResponse<[ProductCategory]> {
        throw Abort(.notImplemented)
    }

    func get(_ request: V2CatalogProductsGetOperationRequest) async throws -> GeneratedResponse<V2CatalogProductsProduct> {
        throw Abort(.notFound, reason: "There is no product \(request.productId)")
    }
}
```

A service that you do not supply answers `501`.

## Check credentials

Routes of `.secured` operations call `requireAuthorization` on your `GeneratedSecurityMiddleware` before the service, and routes of `.optional` operations call `authorizeOptional`. Throw `Abort(.unauthorized)` to reject a request. As soon as the package has such an operation, the generated `routes` functions require a `security` argument and the scaffolded `configure` throws `MissingSecurityMiddlewareError` at startup without one:

```swift
struct TokenSecurity: GeneratedSecurityMiddleware {
    func requireAuthorization(_ request: GeneratedSecurityRequest) async throws {
        guard request.headers["Authorization"] == "Bearer secret" else {
            throw Abort(.unauthorized)
        }
    }

    func authorizeOptional(_ request: GeneratedSecurityRequest) async throws {
        // Check the token when there is one.
    }
}

func configure(_ app: Application, services: GeneratedApiServices) throws {
    try routes(app, services: services, security: TokenSecurity())
}
```

`AllowAllGeneratedSecurityMiddleware()` accepts every request. Pass it explicitly only when something in front of the application already authenticates requests, or in tests.

Security and the service read headers and cookies from the same `GeneratedRequestHeaders`, so the value your middleware checks is the value the service receives:

- `request.headers["Authorization"]` finds a header whatever the case of its name.
- A request that repeats `Authorization` gets a `400` before the middleware runs.
- The values of any other repeated header are joined with a comma, in the order they were sent.
- `request.cookies["session"]` is percent-decoded once and has no surrounding quotes. A value that is not valid percent-encoding is passed on unchanged. The first of several cookies with the same name wins.

An unsecured operation without header or cookie parameters ignores both.

## Read request bodies

Bodies have a [size limit](/docs/roundtrip-generator/documentation/request-body-limits/). The body is read before your security code runs, but `GeneratedSecurityRequest` does not contain it. To check a signature over the body, put a Vapor middleware on the routes. It runs before the body is read, so it calls `try await request.body.collect(max:).get()` itself, with a limit that fits. The generated route then uses the collected body.

- **JSON** operations accept `application/json` and media types that end in `+json`, such as `application/merge-patch+json`. Anything else gets a `415`. The body is always decoded with the JSON decoder in Vapor's `ContentConfiguration`, whatever the `Content-Type` of the request.
- **Dates** with a fraction are read even if that decoder uses `.iso8601`. A date that does not exist, or that is not written like `2026-12-24T10:20:40Z` or `2026-12-24T10:20:40.123+02:00`, gets a `400`, also in a parameter.
- **Multipart** operations answer `400` to a request without a boundary, and to a body without its closing boundary, such as an upload that was cut off. A form without parts is valid and leaves every part absent.

## Send an event stream

An [event stream](/docs/roundtrip-generator/documentation/event-streams/) has a `Sendable` enum of its events, named after the request type of the operation with `Event` at the end. An event with data has it as an associated value. The service returns the events as an `AsyncThrowingStream`:

```swift
func generateReport(_ request: ShowcaseEventStreamsGenerateReportOperationRequest) async throws
    -> GeneratedResponse<AsyncThrowingStream<ShowcaseEventStreamsGenerateReportOperationEvent, any Error>> {
    let events = AsyncThrowingStream<ShowcaseEventStreamsGenerateReportOperationEvent, any Error> { continuation in
        continuation.yield(.progress(.init(percent: 50)))
        continuation.finish()
    }
    return GeneratedResponse(value: events)
}
```

A resumable operation returns `AsyncThrowingStream<StreamMessage<Event>, any Error>`, so that the service can set the `id` of each event. Its request has the `Last-Event-ID` header as `lastEventId`.

The route sends the events as server-sent events, with `Content-Type: text/event-stream`, `Cache-Control: no-cache`, and `X-Accel-Buffering: no`. It sends a `: keep-alive` comment every 15 seconds. Change the interval while you configure the application:

```swift
func setKeepAlive(_ app: Application) {
    app.generatedEventStreams = GeneratedEventStreamConfiguration(keepAliveInterval: 5)
}
```

- An error before the service returns, a security failure, and an unexpected status have their usual response. After that, an error in the sequence, or an event that can't be encoded, aborts the connection.
- The Swift client on Apple platforms [does not see that](/docs/roundtrip-generator/documentation/event-streams/#streams-that-are-cut-off), so end a stream that is not endless with an event of its own.
- When the client disconnects, the next write fails and the sequence is cancelled. An idle stream notices at the next keep-alive.

## Serve a message channel

A [message channel](/docs/roundtrip-generator/documentation/message-channels/) has two `Sendable` enums, named after the request type of the operation with `ClientMessage` and `ServerMessage` at the end. The service receives the client messages and returns the server messages:

```swift
func chat(
    _ request: ShowcaseWebSocketsChatOperationRequest,
    messages: AsyncThrowingStream<ShowcaseWebSocketsChatOperationClientMessage, any Error>
) async throws -> AsyncThrowingStream<ShowcaseWebSocketsChatOperationServerMessage, any Error> {
    AsyncThrowingStream { continuation in
        let reader = Task {
            do {
                for try await message in messages {
                    if case .typing = message {
                        continuation.yield(.memberTyping(.init(nickname: request.nickname ?? "anonymous")))
                    }
                }
                continuation.finish()
            } catch {
                continuation.finish(throwing: error)
            }
        }
        continuation.onTermination = { _ in reader.cancel() }
    }
}
```

Read `messages` inside the sequence that you return, never before you return. The route accepts the WebSocket only when the function returns. Until then, security failures, parameter errors, and errors that the function throws have their usual HTTP responses. A `GET` without `Upgrade: websocket` gets `426 Upgrade Required` and never reaches the service.

Before security and parameters are checked, the route copies the headers that a browser sends [as subprotocol entries](/docs/roundtrip-generator/documentation/message-channels/#headers-in-a-browser) into the request. It selects the `roundtrip` subprotocol whenever a client offers it. It does not check `Origin`.

Client messages that the channel does not declare are skipped. The route closes the channel with these codes:

| Code | Cause |
| --- | --- |
| `1000` | The returned sequence finished. |
| `1003` | A binary frame arrived. |
| `1007` | A frame is not a JSON object with a string `type`, or declared data does not decode. |
| `1008` | More client messages wait than the incoming buffer holds. |
| `1009` | A client message is larger than the size limit. |
| `1011` | The returned sequence threw, or a server message can't be encoded. |

`messages` ends normally when the channel closes with `1000`. Otherwise it throws `GeneratedMessageChannelClosed` with the close code, which is `1006` when the client disconnects without a close frame. The returned sequence is cancelled after `messages` has ended, so a service that stops reading when it is cancelled still sees the code.

The server pings every 15 seconds, and ends a channel that has not answered the previous ping. Change the interval, the size limit (1 MiB), and the incoming buffer (64 messages) while you configure the application:

```swift
func setChannelLimits(_ app: Application) {
    app.generatedMessageChannels = GeneratedMessageChannelConfiguration(pingInterval: 30, maxMessageSize: 64 * 1024, incomingBufferSize: 16)
}
```

Vapor's frame limit rejects a single frame over the size limit before buffering it. A message split into several frames is only checked once it has been reassembled, because Vapor's WebSocket upgrade does not expose the frame aggregator's limits.

## Path parameters with several names

Vapor needs one name for a path parameter that several routes of the same method share. When operations name it differently, such as `GET /users/{id}` and `GET /users/{user_id}/posts`, their routes use the name of the operation declared first. Only code that calls `req.parameters.get(_:)` itself sees this name; the request types keep the names of the contract.

## Routes with a fixed segment

Vapor's router does not go back to a parameter once a fixed segment matched, so `GET /users/me` would hide `GET /users/{id}/posts` from `/users/me/posts`. The generated controller registers that path for the second operation too, whose `id` is then `me`. When a request matches several operations, the one with the first fixed segment from the left runs, as in Express. The generator only knows the routes of the contract: a route that you register yourself, such as `/users/settings`, still hides `/users/settings/posts`.
