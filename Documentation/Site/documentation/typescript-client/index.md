---
title: "Generate a TypeScript client"
description: "Write a typed package for browsers and Node.js, with optional TanStack Query helpers."
group: Guides
order: 7
---

# Generate a TypeScript client

```swift
import Foundation
import GeneratorModels
import TypeScriptApiGenerator

let status = ApiService(name: "Status", operations: [
    .get(name: "get", path: .relative("/status"))
])
let package = ApiPackage(
    name: "Example",
    targetDirUrl: URL(fileURLWithPath: "../typescript-api"),
    modules: [ApiModule(name: "Meta", definitions: [status])]
)

try TypeScriptApiPackageGenerator(
    package: package,
    options: TypeScriptGeneratorOptions(
        packageName: "@example/api",
        packageVersion: "1.0.0",
        sourceDirectory: "src/generated",
        flavor: .tanStackQuery
    )
).write()
```

The `.plain` flavor writes the runtime, models, requests, API interfaces, services, and the entry point of the package. The `.tanStackQuery` flavor adds query helpers.

Build the package, and use it as a workspace package or a published one:

```sh
npm install --prefix ../typescript-api
npm run --prefix ../typescript-api build
```

To write only sources into an app, see [Add generated code to an existing project](/docs/roundtrip-generator/documentation/existing-projects/).

## Runtime dependencies

The client needs no package at run time. It uses the `fetch` of the platform, and the global `WebSocket` for [message channels](#use-a-message-channel).

| Package | When |
| --- | --- |
| `@tanstack/react-query` 5 | Only with the `.tanStackQuery` flavor, as a peer dependency |
| `typescript` 7 | To compile the package. An existing project should also compile the sources with TypeScript 7. |

## Create a client and call an operation

```ts
const api = new ApiModules(new ApiClient({ baseUrl: "https://api.example.com", apiKey: token }));
const controller = new AbortController();
const product = await api.catalogModule.productsApi.get({ productId: "p1" }, controller.signal);
```

The path of an operation is added to the path of `baseUrl`: with `https://example.com/api`, `/items` is `https://example.com/api/items`. The query of an absolute or runtime URL is sent unchanged, and query parameters are added after it.

Every operation takes an `AbortSignal` as its optional second argument. Aborting it cancels the request, and the promise rejects with the reason of the signal.

Dates are `Date`, URLs are `URL`, and binary data in JSON is an `ArrayBuffer`, wherever they are, also in `PagedResults` and `LocalizedData`. A request, response, event, or message can also be a single value, or a list or map of values.

## Use the TanStack Query helpers

Every query and mutation key starts with the [API major](/docs/roundtrip-generator/documentation/api-majors/) of the operation, so the clients of two majors can share one `QueryClient`: `["v2", "CatalogProductsApi", "get_", request]`. The key of an operation without majors has none, and the clients of several majors share its data.

If your app has several clients of the same API, such as one for each account, pass a key prefix of your own to keep their data apart:

```ts
const options = catalogProductsGetQueryOptions(api.catalogModule.productsApi, { productId: "p1" }, ["account", accountId]);
await queryClient.invalidateQueries({ queryKey: ["account", accountId] });
```

The query helpers pass the signal of TanStack Query, which cancels the request of a query that nobody observes any more. Mutations have no signal. There are no helpers for event streams and message channels.

## Read an event stream

An [event stream](/docs/roundtrip-generator/documentation/event-streams/) returns `Promise<AsyncIterable<Event>>`. `Event` is a discriminated union, named like the request type of the operation with `Event` in place of `Request`, such as `ShowcaseEventStreamsGenerateReportEvent`. Its `type` is the event's name in generated code:

```ts
const api = new ApiModules(new ApiClient({ baseUrl: "https://api.example.com", apiKey: token }));
const controller = new AbortController();
const events = await api.showcaseModule.eventStreamsApi.generateReport({ body: { query: "sales" } }, controller.signal);
for await (const event of events) {
    switch (event.type) {
        case "rowReady":
            console.log(event.data.value);
            break;
        case "completed":
            console.log(event.data.rowCount);
            break;
    }
}
```

- The promise resolves when the success headers arrive. Another status rejects it with `ApiError`.
- Aborting the signal, leaving the loop early, or calling `return()` on the iterator closes the connection, also before the first event.
- Events that the operation does not declare are skipped. A connection that drops makes the loop throw.
- A resumable operation yields `StreamMessage<Event>` values, with the event and the last event `id`. Its request has an optional `lastEventId`, sent as `Last-Event-ID`. The client ignores `retry:` and never reconnects.

Event streams need a `fetch` that can stream, with a readable `Response.body`. Browsers and Node.js have one. Some runtimes, such as React Native, do not, and the call rejects with `ApiError` there.

### What the client checks

The decoders of ordinary responses are lenient. Event data, the messages of a server, and dynamic objects are checked against the contract first:

- Required properties must be there and not `null`. Optional ones may be absent, and `null` only if they are nullable.
- Every value must have the JSON type of its schema, in nested objects, arrays, and maps too. Strings, string enums, dates, UUIDs, URLs, and base64 data are JSON strings. Integers, doubles, and integer enums are JSON numbers.
- Unknown properties are accepted, so a server can add fields. A dynamic object with an unknown discriminator is left to its decoder.

Data that does not fit ends the loop with a `TypeError` that names the event and the path, such as `row_ready.value is missing`. Malformed JSON ends it with a `SyntaxError`. The decoder of a dynamic object makes the same check in any response. Only types that need this check get a generated `check…` function.

## Use a message channel

A [message channel](/docs/roundtrip-generator/documentation/message-channels/) returns `Promise<MessageChannel<ClientMessage, ServerMessage>>`. The two unions are named like the request type of the operation, with `ClientMessage` and `ServerMessage` in place of `Request`:

```ts
const channel = await api.showcaseModule.webSocketsApi.chat({ roomId: "lobby", nickname: "ada" }, controller.signal);
channel.send({ type: "say", data: { requestId: "r1", text: "hello" } });
for await (const message of channel) {
    if (message.type === "message") console.log(message.data.text);
}
```

The client uses the global `WebSocket`, so a runtime without one is not supported. It makes a `ws:` or `wss:` URL from the base URL, the path, and the query parameters. Browsers can't set headers on a WebSocket, so the client sends the default headers, `Authorization` of a secured operation, and the header parameters [as subprotocol entries](/docs/roundtrip-generator/documentation/message-channels/#headers-in-a-browser).

- The promise resolves when the server accepts the handshake. A refused one rejects it with `ApiError.connectionFailed()`, because browsers don't show the status.
- `send(message)` sends in the order of the calls, and throws `ApiError` after the channel closed.
- `close()`, aborting the signal, or leaving the loop early closes the channel with `1000`.
- The loop skips messages that the operation does not declare, and ends normally when the channel closes with `1000`. Otherwise it throws a `MessageChannelClosedError` with the code and the reason.
- The client answers pings but sends none. It has no idle timeout and never reconnects.

| Code of the error | Cause |
| --- | --- |
| `1003` | A binary message |
| `1007` | A message that is not a JSON object with a string `type`, or data that does not decode |
| `1008` | A 65th message that waits to be read |
| `1009` | A message over 1 MiB |

The standard `WebSocket` can't send these codes. The client closes the connection without a code, and the server sees `1005`. Change the limits with `ApiClientOptions.messageChannels` (`maxMessageBytes` and `bufferSize`).

## Names in the package

The package entry point re-exports every generated file, so each exported name must be unique across them. A model may share a name with a runtime export, such as a `Url` model's `decodeUrl`, and the entry point exports the model's. Any other shared name fails generation with `ambiguousExports`, for example a model named `AdminUsersGetRequest` next to the `get` operation of the `Users` service in the `Admin` module. Rename the model, or the module, service or operation. Generation also refuses two services or operations whose joined names are the same, such as `groupsList` of a `User` service and `list` of a `UserGroups` service.

[Names in generated code](/docs/roundtrip-generator/documentation/type-names/#typescript-and-express) has the other rules.
