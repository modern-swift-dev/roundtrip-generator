---
status: accepted
---

# Describe server-sent event streams as an operation response

Add server-sent events (SSE) as a new `ApiResponseBody.eventStream` case on the existing `ApiOperation`, rather than as a separate operation type. Every generator then has to handle the case in its exhaustive switches; a target without support yet fails generation with a clear unsupported-definition error instead of emitting broken code. The first delivery covers every generation target: shared model, OpenAPI, Express backend, TypeScript client, Vapor, Swift client, Spring Boot, Kotlin Multiplatform client and Android client.

An event stream declares named stream events. Each event has a wire name (the SSE `event:` field), an optional mapped name for generated code, and an optional data schema. Data is any `ApiTypeSchema`, JSON-encoded; an event without a schema carries no data. Each operation generates one sum type over its events, shared by that target's clients and servers. Model validation rejects duplicate or empty event lists, `.eventStream` anywhere other than an operation's main response, and acceptable statuses that cannot carry a body. Any HTTP method and request body kind is allowed, so generated clients use streaming HTTP and never the browser `EventSource`, which is GET-only and cannot send authorization headers.

Until the first event, a stream operation behaves like any other operation: security failures, public errors and status validation keep their existing JSON responses and client error types. After the first event, the stream ends normally only when the server closes it. There is no reserved completion or error event; applications declare those as ordinary events. An unexpected server failure aborts the connection, and clients surface that as a transport error.

Resumption is opt-in per operation (`resumable: true`) and application-driven. Resumable operations expose the SSE last event ID on both sides and accept a `lastEventId` that is sent as `Last-Event-ID`. Generated clients never reconnect on their own and ignore `retry:`; reconnection policy belongs to the application.

Wire handling follows the WHATWG specification on every target. Servers write data-less events with an empty `data:` line so that compliant parsers dispatch them, validate every event before writing it, send a `: keep-alive` comment every 15 seconds by default (configurable at runtime, not in the DSL), and set `Cache-Control: no-cache` and `X-Accel-Buffering: no`. Clients skip undeclared event names for forward compatibility and fail the stream on an undecodable payload for a declared event. Generated runtimes carry their own small SSE parser and writer instead of depending on SSE libraries, whose reconnection behavior would conflict with application-driven resumption. The Swift client is the exception: it uses the parser in roundtrip-swift, reached through a RoundTripREST-level entry point so streams keep the base URL, default headers, server trust policy, access-token refresh, error bodies and error publisher of ordinary requests.

Servers return the target's asynchronous sequence wrapped in the existing `GeneratedResponse`, and cancel it when the client disconnects. Spring Boot stays on Spring MVC and bridges the returned `Flow` to an `SseEmitter`. Swift and TypeScript clients return a stream once success headers arrive, so pre-stream errors throw at the call; Kotlin clients return a cold `Flow` that connects on collection, following platform convention.

OpenAPI output moves from 3.1.2 to 3.2.0 for every document, describing each stream as `text/event-stream` with an `itemSchema` over its events.

The implementation specification is tracked in [issue #17](https://github.com/modern-swift-dev/roundtrip-generator/issues/17).

## Amendments from implementation

- The pre-stream boundary is the handler returning its sequence, not the first event. Servers commit the success status and stream headers as soon as the handler returns, so an error thrown by the sequence, or an invalid first event, aborts the connection instead of producing an ordinary error response. Holding the headers until the first event would leave clients of an idle live stream waiting for a response.
- The Swift client rejects event streams on multipart and file-upload operations at generation time, because roundtrip-swift's `serverSentEvents(request:validStatusCode:)` entry point does not send upload bodies. Every other target allows any request body kind.
- Vapor and Spring Boot notice a client disconnect on their next write. On an idle stream that is the next keep-alive comment, so cancellation can lag by up to one keep-alive interval. The Express backend cancels as soon as the connection closes, and does not call the handler when it closed before.
- An aborted connection does not always reach the client as an error. Over HTTP/1.1, `URLSession` on Apple platforms reports it only when the connection closes inside a chunk; when it closes between two chunks, the response looks complete. It gives no sign of the missing last chunk, so roundtrip-swift cannot report it either. Express therefore starts a chunk that it never finishes before it closes the connection. Vapor and Tomcat only write whole chunks and offer no way around that, and a proxy such as nginx frames the chunks again. Applications detect a cut-off stream by declaring a final event, such as `completed`. A reserved event for failures would work everywhere, but contradicts the decision above.
- A Spring Boot `Flow` that is cancelled from within, such as by `withTimeout`, has failed. Only a client that leaves and an application that stops cancel a stream normally.
- Express answers `HEAD` with the `GET` route. The Express backend calls the handler for its status and headers, then ends the response and cancels the stream without reading it.
- Event wire names must fit on one `event:` line: model validation rejects empty names and names containing a line break.
- Clients treat an empty `id:` field as no ID (`id` is absent or null), and never send an empty `Last-Event-ID` header.
