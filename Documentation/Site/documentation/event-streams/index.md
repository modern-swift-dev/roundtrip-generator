---
title: "Stream events from a server"
description: "Declare an operation that answers with server-sent events, and handle streams that end early."
group: Guides
order: 16
---

# Stream events from a server

Use an event stream when a server has more to say after its first answer, such as the progress of a report or new notifications. The server keeps the response open, and sends named events until it closes it. This is the standard for server-sent events (`text/event-stream`). If the client has to send messages too, use a [message channel](/docs/roundtrip-generator/documentation/message-channels/).

## Declare the events

Pass `events:` instead of a response. Each event has a name and, if it carries data, a type:

```swift
import GeneratorModels

let reportRequest = ApiTypeSchema.object("ReportRequest") { ApiModelProperty.string("query") }
let progress = ApiTypeSchema.object("ReportProgress") { ApiModelProperty.double("percent") }
let row = ApiTypeSchema.object("ReportRow") { ApiModelProperty.string("text") }
let summary = ApiTypeSchema.object("ReportSummary") { ApiModelProperty.int32("rows") }

let generateReport = ApiOperation.post(
    name: "generateReport",
    path: .relative("/reports"),
    request: reportRequest.asRef,
    events: .eventStream {
        ApiStreamEvent("progress", progress.asRef)
        ApiStreamEvent("row_ready", row.asRef, propertyName: "rowReady")
        ApiStreamEvent("completed", summary.asRef)
    }
)
```

`row_ready` is the name that is sent, and `rowReady` the one in generated code. Two names can't differ only in case or punctuation, because they would be the same in some target.

An event stream accepts status `200` unless you pass others. They must be 2xx statuses that allow a body. An error before the first event is an ordinary response, so the operation can have [public errors](/docs/roundtrip-generator/documentation/statuses-and-errors/).

## Let a client continue where it stopped

Pass `resumable: true` when the server can continue from an earlier event. The server then gives events an `id`, and a client sends the last one that it received as `Last-Event-ID`:

```swift
let watch = ApiOperation.get(
    name: "watch",
    path: .relative("/reports/events"),
    events: .eventStream(resumable: true) {
        ApiStreamEvent("row_ready", row.asRef, propertyName: "rowReady")
        ApiStreamEvent("heartbeat")
    }
)
```

No generated client reconnects on its own. To continue, open the stream again with the last `id`. An event ID travels in a header, so [it must be ASCII](/docs/roundtrip-generator/documentation/values-on-the-wire/#headers).

## Streams that are cut off

A server that fails in the middle of a stream closes the connection without ending the response, and clients report an error. On Apple platforms, the Swift client cannot always tell: over HTTP/1.1, `URLSession` takes a connection that closes between two chunks of the response for the end of it, and the stream ends without an error.

| Server | The Swift client on Apple platforms | The Swift client on Linux |
| --- | --- | --- |
| Express | reports an error, unless a proxy is in between | reports an error |
| Vapor, Spring Boot | sees the end of the stream | reports an error |

Express closes the connection inside a chunk, which `URLSession` reports. The web servers of Vapor and Spring Boot only write whole chunks, and so do proxies such as nginx. Ktor's Darwin engine also uses `URLSession`, so expect the same of the Kotlin Multiplatform client there.

So when a stream has an end, declare an event for it, such as `completed`. Treat a stream that ends without it as cut off:

<!-- separate example -->

```swift
import Api

struct ReportCutOff: Error {}

func readReport(_ request: ShowcaseEventStreamsApi.ReportRequest, from api: ShowcaseEventStreamsApi) async throws {
    var isComplete = false
    for try await event in try await api.generateReport(request: .init(body: request)) {
        if case .completed = event {
            isComplete = true
        }
    }
    guard isComplete else {
        throw ReportCutOff()
    }
}
```

This sample uses the client of the [sample contract](/docs/roundtrip-generator/documentation/repository-samples/).

For a live stream, treat every end as a lost connection, and open the stream again. When a stream does end with an error on Apple platforms, the events that arrived just before the failure can be missing. A resumable stream sends them again when you open it with the last `id` you received.

## Use it in each target

| Client | Server |
| --- | --- |
| [Swift](/docs/roundtrip-generator/documentation/swift-client/#read-an-event-stream) | [Vapor](/docs/roundtrip-generator/documentation/vapor-server/#send-an-event-stream) |
| [Kotlin Multiplatform](/docs/roundtrip-generator/documentation/kotlin-multiplatform-client/#read-an-event-stream) | [Express](/docs/roundtrip-generator/documentation/express-streaming/#send-an-event-stream) |
| [Android](/docs/roundtrip-generator/documentation/android-client/#read-an-event-stream) | [Spring Boot](/docs/roundtrip-generator/documentation/spring-boot-server/#send-an-event-stream) |
| [TypeScript](/docs/roundtrip-generator/documentation/typescript-client/#read-an-event-stream) | |

The Swift client has no event streams for operations that send a form or a file.
