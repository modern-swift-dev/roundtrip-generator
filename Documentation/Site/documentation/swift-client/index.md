---
title: "Generate a Swift client"
description: "Write a Swift client that uses RoundTrip, add it to a package, and use its event streams and message channels."
group: Guides
order: 4
---

# Generate a Swift client

The Swift client is source code: a type for each service, a request type for each operation, and the models. [Getting started](/docs/roundtrip-generator/documentation/getting-started/) creates one from an empty package. This guide has the details.

## Write the sources

```swift
import Foundation
import GeneratorModels
import SwiftApiGenerator

let status = ApiService(name: "Status", operations: [
    .get(name: "get", path: .relative("/status"))
])
let package = ApiPackage(
    name: "Example",
    targetDirUrl: URL(fileURLWithPath: "../GeneratedApi/Sources/GeneratedApi/Generated"),
    modules: [ApiModule(name: "Meta", definitions: [status])]
)

try ApiPackageGenerator(package: package).write(outputPolicy: .replaceManagedFiles)
```

Generate into a directory that holds only generated files. Keep `Package.swift` and your own code outside it. [Where generated files go](/docs/roundtrip-generator/documentation/generated-files/) explains what the generator replaces.

## Runtime dependencies

The client needs `RoundTrip` and `RoundTripREST` of [roundtrip-swift](/docs/roundtrip-swift/) 4.0.0 or later. The generator does not write a manifest, so add them to the target that holds the client:

```swift title="Package.swift"
dependencies: [
    .package(url: "https://github.com/modern-swift-dev/roundtrip-swift.git", from: "4.0.0")
],
targets: [
    .target(
        name: "GeneratedApi",
        dependencies: [
            .product(name: "RoundTrip", package: "roundtrip-swift"),
            .product(name: "RoundTripREST", package: "roundtrip-swift")
        ]
    )
]
```

Add the modules in `imports` of the `ApiPackage` as well. The generated code imports `Foundation`, `RoundTrip`, and `RoundTripREST` by itself.

## Use it on Linux

Generated clients build on Apple platforms and Linux. They import `Combine` and `FoundationNetworking` only where those exist. `FoundationNetworking` holds `URLRequest` and `URLSession` on Linux.

On Linux, `ApiModules` has no `errorSubject`, because the error publisher of roundtrip-swift needs Combine. API errors are only thrown there. In `ApiPackage.imports` and in `extraImports` of an operation, list only modules that exist on Linux.

## Base URL and headers

The path of an operation is added to the path of the base URL: `/users/{id}` on `https://example.com/v1` gives `https://example.com/v1/users/42`. If your base URL has a path that your operation paths repeat, remove it from one of them.

Headers that an operation sets, `Accept` and `Content-Type` included, win over those of the client's `DefaultHttpHeaderProvider`.

A file, multipart, or binary upload uses the method of its operation, and its `Accept` header is the media type of the response. To let the caller choose, declare an `Accept` or `Content-Type` header parameter. Its value is sent as given, and an optional parameter that stays `nil` falls back to the type of the contract. A body with a wildcard type, such as `image/*`, has no such type, so its `Content-Type` parameter is always required.

Two values of a multipart request are fixed: its `Content-Type`, which contains the boundary of the parts, and an `Accept` of `*/*`, which is also the one of an operation without a response. roundtrip-swift sends that as `application/json`.

<!-- separate example -->

## Read an event stream

The examples below use the client of the [sample contract](/docs/roundtrip-generator/documentation/repository-samples/), in its module `Api`. An [event stream](/docs/roundtrip-generator/documentation/event-streams/) becomes an `Event` enum next to the `Request` of the operation, with one case for each event. The case has the event's name in generated code. An event with data carries the decoded value:

```swift
import Api

func printReport(_ request: ShowcaseEventStreamsApi.ReportRequest, from api: ShowcaseEventStreamsApi) async throws {
    let events = try await api.generateReport(request: .init(body: request))
    for try await event in events {
        switch event {
            case let .progress(progress): print(progress.percent)
            case let .rowReady(row): print(row)
            case let .completed(summary): print(summary)
            case let .failed(failure): print(failure)
        }
    }
}
```

The stream uses the same `RestClientProtocol` as other operations, with its base URL, default headers, API key, server trust policy, and access-token refresh.

- The function returns when the success headers arrive. A status that the operation does not accept throws `ApiError.invalidStatusCode` with the body of the response.
- Events that the operation does not declare are skipped. A declared event that does not decode ends the stream with `ApiError.responseDecodingFailed`.
- Cancelling the task that reads the events closes the connection.
- The client never reconnects on its own. The `Request` of a resumable operation has an optional `lastEventId`, sent as the `Last-Event-ID` header unless it is empty. Its stream yields `StreamMessage<Event>` values, with the event and the last event `id`. To resume, open the stream again with the last `id` that you received.
- The Swift client refuses event streams on multipart and file uploads when you generate it.

On Apple platforms, a stream that is cut off can look like one that ended. See [Streams that are cut off](/docs/roundtrip-generator/documentation/event-streams/#streams-that-are-cut-off).

<!-- separate example -->

## Use a message channel

A [message channel](/docs/roundtrip-generator/documentation/message-channels/) becomes a `ClientMessage` and a `ServerMessage` enum next to the `Request`. The service function returns a `MessageChannel` once the server accepts the handshake:

```swift
import Api
import RoundTripREST

func chat(with api: ShowcaseWebSocketsApi) async throws {
    let channel = try await api.chat(request: .init(roomId: "lobby", nickname: "ada"))
    try await channel.send(.say(ShowcaseWebSocketsApi.ChatDraft(requestId: "r1", text: "hello")))
    for try await message in channel {
        switch message {
            case let .message(message): print(message.text)
            case .roomClosing: channel.close()
            default: break
        }
    }
}
```

The channel uses `RestClientProtocol.webSocket(request:)`, so the base URL, default headers, API key, server trust policy, access-token refresh, and error publisher are those of other requests. Header parameters and `Authorization` are sent as real headers. A refused handshake throws `ApiError.invalidStatusCode`, without a body.

Messages are JSON text frames, written and read with the encoder and decoder of the client:

- `send(_:)` throws once the channel closed. Sends at the same time go out in the order in which they were made.
- Reading skips messages that the operation does not declare.
- Reading ends normally when either side closes the channel with `1000`, for example after `close()`. Otherwise it throws a `MessageChannelError` with the close code and the reason.
- Cancelling the task that reads closes the channel. The channel never reconnects.

| Close code | Cause |
| --- | --- |
| `1003` | A binary message arrived. |
| `1006` | The connection failed without a close frame. |
| `1007` | A declared message did not decode. |
| `1008` | More messages wait than the incoming buffer holds. |
| `1009` | A server message was over 1 MiB, the fixed limit of `WebSocketConnection` in roundtrip-swift. |

The server may not receive the code with which the client ends a channel. `URLSessionWebSocketTask` closes the connection right after it sends the close frame, so a server that is still sending can lose the frame and see `1006`. This is most likely with `1008`, because the server is then sending faster than the client reads. The client's own `MessageChannelError` always has the right code.

A channel holds 64 server messages that you have not read yet. Set another size when you create the service:

```swift
func makeChatApi(client: any RestClientProtocol) -> ShowcaseWebSocketsApi {
    ShowcaseWebSocketsApi(client: client, incomingMessageBufferSize: 256)
}
```

## See also

- [Redirects to another origin](/docs/roundtrip-generator/documentation/redirects/)
- [Names in generated code](/docs/roundtrip-generator/documentation/type-names/)
- [Migrate to a new release](/docs/roundtrip-generator/documentation/migrating/)
