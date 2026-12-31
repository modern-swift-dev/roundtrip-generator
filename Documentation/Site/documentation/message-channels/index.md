---
title: "Exchange messages over a WebSocket"
description: "Declare a message channel, where the client and the server both send typed messages."
group: Guides
order: 17
---

# Exchange messages over a WebSocket

A message channel is an operation that becomes a WebSocket. After the handshake, the client and the server send each other messages until one of them closes the connection. If only the server sends, an [event stream](/docs/roundtrip-generator/documentation/event-streams/) is simpler.

## Declare the messages

List the messages of the client first, and then those of the server:

```swift
import GeneratorModels

let draft = ApiTypeSchema.object("ChatDraft") { ApiModelProperty.string("text") }
let chatMessage = ApiTypeSchema.object("ChatMessage") {
    ApiModelProperty.string("author")
    ApiModelProperty.string("text")
}

let chat = ApiOperation.webSocket(
    name: "chat",
    path: .relative("/rooms/{room_id}/chat"),
    parameters: [
        .path("room_id", .string(), propertyName: "roomId"),
        .query("nickname", .string()).optional
    ]
) {
    ApiChannelMessage("say", draft.asRef)
    ApiChannelMessage("typing")
} serverMessages: {
    ApiChannelMessage("message", chatMessage.asRef)
    ApiChannelMessage("room_closing", propertyName: "roomClosing")
}
```

On the wire, each message is one JSON text frame, `{"type": "say", "data": {"text": "hello"}}`. The `type` is the name of the message, and `data` is there if the message has a type. A peer skips messages that it does not know.

## What a channel can have

- Path, query, and header parameters, and a security policy.
- No cookie parameters, because a browser can't set them on a WebSocket.
- No request body, and no [idempotency key](/docs/roundtrip-generator/documentation/idempotency-keys/).
- No public errors or other success responses, because a client can't read the body of a refused handshake.

The handshake is a `GET` that is answered with `101`. In Express and Spring Boot, a channel can share its path with an ordinary `GET`. The Vapor and OpenAPI generators refuse that.

## Headers in a browser

Browsers can't set headers on a WebSocket. The TypeScript client offers the subprotocol `roundtrip`, followed by one entry for each header: `roundtrip.header.<name>.<value>`, with both encoded as base64url without padding. The generated servers read these entries as headers. A header that the request really has always wins.

Any page can offer any entry. So every generated server ignores entries for headers that browsers or proxies set and servers trust: `Cookie`, `Origin`, `Referer`, `Host`, `Forwarded`, `X-Forwarded-*`, `X-Real-IP` and similar headers with the address of a client, `Via`, `Proxy-*`, `Sec-*`, and connection headers. The full list is `ApiMessageChannel.reservedSubprotocolHeaders`.

If your gateway adds other headers that the application trusts, such as `X-User-Id`, make it set them on every request, even when they are empty.

## Use it in each target

| Client | Server |
| --- | --- |
| [Swift](/docs/roundtrip-generator/documentation/swift-client/#use-a-message-channel) | [Vapor](/docs/roundtrip-generator/documentation/vapor-server/#serve-a-message-channel) |
| [Kotlin Multiplatform](/docs/roundtrip-generator/documentation/kotlin-multiplatform-client/#use-a-message-channel) | [Express](/docs/roundtrip-generator/documentation/express-streaming/#serve-a-message-channel) |
| [Android](/docs/roundtrip-generator/documentation/android-client/#use-a-message-channel) | [Spring Boot](/docs/roundtrip-generator/documentation/spring-boot-server/#serve-a-message-channel) |
| [TypeScript](/docs/roundtrip-generator/documentation/typescript-client/#use-a-message-channel) | |

In every target, the peer that receives checks each message, and closes the channel with a code that says what was wrong. Only the TypeScript client [can't send these codes](/docs/roundtrip-generator/documentation/typescript-client/#use-a-message-channel). No client reconnects on its own.
