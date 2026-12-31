---
title: "Stream events and messages with Express"
description: "Return an async iterable from an Express handler to send events or serve a WebSocket."
group: Guides
order: 12
---

# Stream events and messages with Express

This guide is about the handlers of a [generated Express server](/docs/roundtrip-generator/documentation/express-server/) for [event streams](/docs/roundtrip-generator/documentation/event-streams/) and [message channels](/docs/roundtrip-generator/documentation/message-channels/).

## Send an event stream

The events of an operation are a union, named after the operation with `Event` at the end. Each event has a `type`, its name in generated code, and `data` if it has any. The handler returns an `AsyncIterable` of them, directly or in `generatedResponse(...)`, and gets an `AbortSignal` as its third argument:

```ts
const handlers: GeneratedHandlers = {
    showcaseEventStreamsGenerateReport: async (input, context, signal) => {
        const report = await reports.open(input.body); // a thrown error here is still a pre-stream error
        return (async function* () {
            for await (const row of report.rows(signal)) {
                yield { type: "rowReady", data: row };
            }
            yield { type: "completed", data: report.summary() };
        })();
    }
};
```

Until the handler returns, the operation behaves like any other, with the usual responses for security failures, public errors, and statuses. Then the route sends the status and your headers, with `Content-Type: text/event-stream`, `Cache-Control: no-cache`, and `X-Accel-Buffering: no`.

Each event is written with its name on the wire as `event:`, and its data as one `data:` line of JSON. An event without data has an empty `data:` line. The stream ends when the iterable does.

### When something fails

An event that is not valid, or an error in the iterable, aborts the connection after the events that were already written. The connection closes inside an unfinished chunk, because [some clients](/docs/roundtrip-generator/documentation/event-streams/#streams-that-are-cut-off) only report that. These errors do not reach your error middleware.

### When the client leaves

The route aborts the `AbortSignal`, and calls `return()` on the iterator. This runs the `finally` blocks of an async generator, once the step that it waits for has ended. Pass the signal to whatever the generator waits for, so that it stops soon.

The handler is not called for a client that has already left, for example while you looked up its session. If the client leaves while the handler prepares the stream, the signal aborts, and `return()` is called before any event is read.

Express also answers `HEAD` with the route of a `GET`. The handler runs, so the status and headers are the same, but the response ends after the headers. The signal aborts, and `return()` is called before any event is read. Neither runs the body of an async generator, so release what the handler itself opened when the signal aborts.

### Keep the connection open

The route writes a `: keep-alive` comment every 15 seconds. Change the interval with `GeneratedRouteOptions.eventStreamKeepAliveIntervalMs`.

### Resume a stream

The handler of a resumable operation gets the `Last-Event-ID` header as the optional `lastEventId` of its input. It yields `StreamMessage<Event>` values, `{ event, id? }`, so that it chooses the `id:` of each event. `runtime.ts` exports the type.

### Convert the data of events

Like the output of other operations, the data of an event can have a schema. An event stream has a `GeneratedEventStreamBinding`, with an optional `input` and a schema for each event in `events`:

```ts
const bindings = {
    showcaseEventStreamsGenerateReport: {
        events: {
            rowReady: domainRowSchema.transform(toReportRow)
        }
    }
};

const handlers: GeneratedHandlers<typeof bindings> = {
    showcaseEventStreamsGenerateReport: async (input, context, signal) => (async function* () {
        for await (const row of reports.rows(input.body, signal)) {
            yield { type: "rowReady", data: row }; // a domain row, transformed by the binding
        }
    })()
};

registerGeneratedRoutes(app, handlers, bindings);
```

A value that the schema refuses aborts the connection, like any other event that is not valid.

Data with an external type, or a generic one other than `PatchableValue`, needs a schema, and registration fails without it. An `output` schema does not apply to event streams. It is a type error, and registration fails.

### Use the codec of an event

For events that you write elsewhere, the package exports `<Operation>EventWireSchema`, a Zod schema for `{ type, data? }` as it is sent, and `encode<Operation>Event`, which converts an event and checks it.

## Serve a message channel

The messages of a channel are two unions, with `ClientMessage` and `ServerMessage` at the end of their names. The handler gets the client messages as an `AsyncIterable` and an `AbortSignal`, and returns an `AsyncIterable` of server messages:

```ts
const handlers: GeneratedHandlers = {
    showcaseWebSocketsChat: async (input, context, incoming, signal) => {
        const room = await rooms.join(input.roomId, context); // a thrown error here is still an HTTP error
        return (async function* () {
            for await (const message of incoming) {
                if (message.type === "typing") yield { type: "memberTyping", data: { nickname: room.nickname } };
            }
        })();
    }
};
```

Returning the iterable accepts the WebSocket, so read `incoming` inside it, never before you return. Until the handler returns, errors have their usual HTTP responses.

### Attach the server

Express has no WebSockets, so the runtime uses the `ws` package. A standalone package lists it. In an existing project, add `ws` and `@types/ws` yourself.

Call `attachGeneratedWebSockets(server, app)` from `runtime.ts` once, after `listen()`. If the app has the routes of several generated servers, such as two API majors, the function of any of them serves the channels of all. A server takes one app: attaching the same one again changes nothing, and attaching another one throws.

### Requests that open a channel

- An `upgrade` request goes to your Express app, so security, context, and parameters work as for any route. An error, or a request that matches no channel, gets an ordinary HTTP response, and the socket closes.
- A handshake reaches the channel whatever `GET` operations match its path. Every other request goes to those operations, each with its own policy.
- A `GET` on the path of a channel that no operation serves gets `426 Upgrade Required`, with `Connection: Upgrade` and `Upgrade: websocket`. The policy of the channel does not run.
- A request that offers another upgrade, such as the `h2c` of Java's `HttpClient`, stays an ordinary request.
- The handler is not called for a client that has already left. The signal aborts if the client leaves while the handler prepares the channel.

Before any middleware runs, `attachGeneratedWebSockets` copies the headers that a browser sends [as subprotocol entries](/docs/roundtrip-generator/documentation/message-channels/#headers-in-a-browser) into the request. The handshake selects the `roundtrip` subprotocol whenever a client offers it, and accepts clients that offer none.

### Limits and close codes

Each message is one JSON text frame. Messages that the operation does not declare are skipped. The channel closes with these codes:

| Code | Cause |
| --- | --- |
| `1000` | The returned iterable finished. |
| `1003` | A binary frame arrived. |
| `1007` | A frame is not a JSON object with a string `type`, or declared data does not decode. |
| `1008` | A 65th message waits for the handler. |
| `1009` | A message is larger than 1 MiB. |
| `1011` | The iterable threw, or yielded a message that is not valid. |

The server pings every 15 seconds, and ends a connection that has not answered the previous ping. Change the limits with `GeneratedRouteOptions.messageChannels`: `maxMessageBytes`, `bufferSize`, and `pingIntervalMs`.

However the channel closes, `incoming` ends, the signal aborts, and the route calls `return()` on the iterator. `incoming` ends normally on `1000`. Otherwise it throws a `GeneratedMessageChannelClosedError` with the code and the reason.

### Schemas and codecs

A channel has a `GeneratedMessageChannelBinding`, which only takes an `input` schema. Messages have no schemas of their own. The generator refuses a message whose data has an external type, or a generic one other than `PatchableValue`.

`decode<Operation>ClientMessage` reads a client message as it was sent. `<Operation>ServerMessageWireSchema` and `encode<Operation>ServerMessage` check and convert a server message.
