---
status: accepted
---

# Describe WebSockets as typed message channels

Add WebSockets as a new `ApiResponseBody.messageChannel` case on the existing `ApiOperation`, the same way [ADR-0003](0003-server-sent-event-streams.md) added event streams. Every generator handles the case in its exhaustive switches, and a target without support yet fails generation with a clear unsupported-definition error. The first delivery covers every generation target.

A message channel declares two lists of named channel messages: the client messages the client may send, and the server messages the server may send. Each message has a wire name, an optional mapped name for generated code and an optional JSON data schema, like a stream event. Either side sends at any time. The channel has no built-in request/response correlation: applications that pair requests with replies declare a request ID in their schemas and match it themselves. A generated RPC layer, with correlation IDs, timeouts and orphaned replies in six runtimes, costs more than it is worth before an application needs it.

An `ApiOperation.webSocket(...)` shorthand builds the operation: `GET`, no request body, acceptable status `101`. Model validation rejects anything else, because only a `GET` handshake upgrades. It also rejects:

- a direction that declares no messages;
- empty or duplicate wire names, and colliding mapped names, within one direction (the same name may appear in both directions);
- cookie parameters, because a browser client cannot set them on a WebSocket;
- the idempotency key, because a long-lived channel has no stored response to replay;
- public errors and success response overrides, because neither `URLSession` nor a browser can read the body of a refused handshake;
- a message channel anywhere other than an operation's main response.

## Wire format

Every message is one text frame holding a JSON object, `{"type": "<wire name>", "data": <data>}`, with `data` omitted for a message without a schema. This is the WebSocket counterpart of the SSE `event:` and `data:` lines. Binary messages are out of scope: a receiver closes the connection with `1003` on a binary frame.

Receivers skip a message whose `type` they do not declare, for forward compatibility. A frame that is not a JSON object with a string `type`, or a declared message whose data does not decode, closes the connection with `1007`, on servers and clients alike. Servers validate every message they receive and every message they send, as they do for request and response bodies, and close with `1011` when an outgoing message is invalid.

Every target limits a message to 1 MiB by default, configurable at runtime, and closes the connection with `1009` when a received message is larger. The Swift client is the exception: roundtrip-swift's `WebSocketConnection` fixes its limit at 1 MiB. Received messages wait in a buffer of 64 messages by default, also configurable at runtime, until the application consumes them; a receiver whose buffer overflows closes the connection with `1008` instead of growing without bound or stalling the connection.

The TypeScript client cannot send these codes: the standard `WebSocket.close()` accepts only `1000` and `3000`–`4999`. Where another receiver would close with `1003`, `1007`, `1008` or `1009`, the TypeScript client closes without a code, so the server sees `1005` and ends its incoming messages with an error, and it ends its own iteration with an error carrying the code the other targets send. Mapping the codes into the `4000` range was rejected, because it would invent close codes the protocol already defines.

## Headers and credentials

Native clients (Swift, Kotlin Multiplatform, Android) send the `Authorization` header and header parameters like any other operation. Browsers cannot set headers on a WebSocket, so the TypeScript client carries every header in `Sec-WebSocket-Protocol` instead, whatever runtime it runs on: it offers the subprotocol `roundtrip`, followed by one `roundtrip.header.<name>.<value>` entry per header, where the name and the value are each base64url-encoded without padding. `Authorization` is one such header. The client uses the global `WebSocket` and has no injectable constructor; a runtime without one is unsupported.

Generated servers decode these entries into request headers before security and parameter parsing run, so the security middleware and the handler see ordinary headers. A header the request really carries wins over an entry with the same name. Servers ignore entries for headers that browsers or proxies set and servers trust, such as `Cookie`, `Origin`, `Host`, `Forwarded`, `X-Forwarded-*`, `X-Real-IP`, `Proxy-*` and `Sec-*`, because any page chooses its subprotocols freely and proxies do not strip them. The list lives in `ApiMessageChannel.reservedSubprotocolHeaders`. An allowlist of the declared parameters was rejected, because the TypeScript client also sends the application's default headers this way. Servers answer by selecting `roundtrip`, never echoing an entry, select it whenever a client offers it, and accept clients that offer no subprotocol. Credentials stay out of URLs and access logs, unlike a query parameter. Servers accept handshakes from any `Origin`: channel credentials travel in headers or subprotocol entries that a browser never adds on its own, so a cross-site page cannot borrow them. An application whose security middleware authenticates with cookies must check `Origin` itself. Authentication happens once, at the handshake: a channel outliving its token stays open, and applications that need to end it declare a server message and close.

## Lifecycle

Before the upgrade, a message channel behaves like any other operation: security, parameter validation and errors the handler throws produce the existing HTTP error responses. A plain `GET` without `Upgrade: websocket` gets `426 Upgrade Required` and never reaches the handler. Clients surface a refused handshake through their existing status error types, without a body. A browser does not expose the handshake status, so the TypeScript client reports a refused handshake as a connection error. Ktor drops the status of a refused WebSocket handshake other than `401` on both of its engines, so the Kotlin Multiplatform client reports those refusals as a connection error too.

A server handler receives the typed input and the incoming client messages as the target's asynchronous sequence, and returns the target's asynchronous sequence of server messages. Returning the sequence is the upgrade boundary, as returning the event sequence is for event streams, so the handler consumes incoming messages from inside the sequence it returns, never before returning.

- The server sequence finishing closes the connection with `1000`; the sequence throwing closes it with `1011`.
- The client closing or disconnecting ends the incoming sequence (normally on `1000`, with an error otherwise) and cancels the server sequence.
- Servers send a ping every 15 seconds by default (configurable at runtime, not in the DSL) and terminate a connection that has not answered the previous ping. Clients answer pings, never ping on their own and have no idle timeout.

A generated client operation returns a channel object once the server accepts the handshake, on every client target. The channel sends client messages, is iterated (or collected) for server messages, and closes.

- `close()` sends `1000` and ends iteration normally.
- A `1000` close from the server ends iteration normally; any other close code, or a connection failure, ends it with a transport error that carries the close code and reason.
- Sending after the channel closed throws. Concurrent sends go out in the order they were made. A send the transport cannot queue, such as OkHttp's outgoing queue limit on Android, throws instead of blocking.

Clients never reconnect on their own; reconnection policy belongs to the application, as it does for event streams. There is no resumption, and no application-defined close codes: applications that need a structured ending declare a server message for it.

## Generated code

Each operation generates two sum types, named after the target's operation types with `ClientMessage` and `ServerMessage` suffixes, in the same shape as the target's stream event types. Servers use the native WebSocket support of their framework: Vapor's `WebSocket`, Spring's `WebSocketHandler` without STOMP (staying on Spring MVC), and the `ws` package for the Express backend, which has none. Clients use roundtrip-swift's `RestClient.webSocket(request:)`, the standard `WebSocket` in TypeScript, Ktor's `WebSockets` plugin in Kotlin Multiplatform and OkHttp's `WebSocket` on Android. The Swift client goes through roundtrip-swift so channels keep the base URL, default headers, server trust policy, access-token refresh and error publisher of ordinary requests. Every generated Swift client requires roundtrip-swift 2.0.0 or later (1.3.0 when this decision was made), whether or not its contract declares a channel, so there is one package template.

The Express backend runs the handshake through the Express app, so the existing security, context and parameter middleware apply unchanged. Generated routes never own the HTTP server, so the backend exports `attachGeneratedWebSockets(server, app)`, which the application calls once after `listen()`. It listens for `upgrade` events, hands each request to the app with a real `ServerResponse` bound to the socket, and completes the upgrade with `ws` in `noServer` mode when the generated route accepts it. A route that refuses writes its ordinary HTTP error response to the socket.

Generated Android mocks follow the existing calls-and-handler pattern. A channel operation's handler receives the operation input and returns a generated `TestMessageChannel<ClientMessage, ServerMessage>`, which records the client messages sent through it and lets a test emit server messages and close it with any code and reason.

## OpenAPI

OpenAPI 3.2 cannot describe WebSockets. Each message channel is documented as the `GET` handshake it is, with its parameters, security and a `101` response, plus an `x-websocket` extension that references a `oneOf` schema per direction over the message envelopes, which go in `components`.

## Out of scope

- Binary messages.
- Generated request/response correlation.
- Generated connection registries, rooms or broadcast: applications that fan out messages keep their own set of open channels.
- Reconnection and resumption.
- Application-defined close codes.
- Re-authentication during a channel's life.
- AsyncAPI output.
