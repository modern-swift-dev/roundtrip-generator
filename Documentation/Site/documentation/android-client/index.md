---
title: "Generate an Android client"
description: "Write an Android library with Retrofit, OkHttp, and suspend functions."
group: Guides
order: 6
---

# Generate an Android client

This client is an Android library with `suspend` functions. For code that Android and iOS share, use [the Kotlin Multiplatform client](/docs/roundtrip-generator/documentation/kotlin-multiplatform-client/).

```swift
import Foundation
import GeneratorModels
import KotlinAndroidApiGenerator

let status = ApiService(name: "Status", operations: [
    .get(name: "get", path: .relative("/status"))
])
let package = ApiPackage(
    name: "Example",
    targetDirUrl: URL(fileURLWithPath: "../android-api"),
    modules: [ApiModule(name: "Meta", definitions: [status])]
)

try KotlinAndroidApiPackageGenerator(
    package: package,
    options: KotlinAndroidGeneratorOptions(
        basePackage: "com.example.api",
        gradle: KotlinAndroidGradleOptions(
            projectName: "example-android-api",
            moduleName: "generated-api",
            group: "com.example",
            version: "1.0.0",
            artifactId: "example-android-api"
        ),
        generateRuntime: true,
        generateKoinModule: false,
        generateMocks: false
    )
).write()
```

This writes a Gradle project with a module `generated-api`, whose sources are in `src/main/kotlin`. Publish its `release` artifact to Maven, or include the module in your Android build. The project has the properties of a Gradle wrapper but not its script, so run it with Gradle 9.9.4 or create a wrapper.

To write only sources into a module that you own, see [Add generated code to an existing project](/docs/roundtrip-generator/documentation/existing-projects/). Use `KotlinAndroidGradleOptions(overwritePolicy: .neverOverwriteExisting)` if generation should fail instead of replacing files.

## Runtime dependencies

The version catalog of the project declares these libraries, and `KotlinAndroidGradleOptions` has the version of each:

| Library | Used for |
| --- | --- |
| Retrofit 3 and OkHttp 5 | HTTP, event streams, and WebSockets |
| kotlinx.serialization, kotlinx-datetime, kotlinx-coroutines | JSON, dates, and asynchronous calls |
| `desugar_jdk_libs` | Java APIs on old Android versions |
| Koin | Only with `generateKoinModule: true` |

The project uses the built-in Kotlin of AGP 9.5.3, compile SDK 37, and minimum SDK 23, with Java 17 bytecode and a Java 21 toolchain. Its manifest asks for the Internet permission. Kotlin and the serialization plugin share one version.

ktlint checks your own tests and build scripts, and leaves the generated sources out.

## Create a client

The app owns the `OkHttpClient`, and supplies the configuration through providers that can suspend:

```kotlin
val client = createRestClient(
    httpClient = OkHttpClient(),
    baseUrlProvider = BaseUrlProvider { "https://api.example.com" },
    apiKeyProvider = ApiKeyProvider { tokenStore.currentToken() },
    defaultHttpHeaderProvider = DefaultHttpHeaderProvider {
        mapOf("Accept-Language" to "en")
    },
    json = Json { ignoreUnknownKeys = true },
)
```

Pass this client to a generated service. Set `generateKoinModule: true` to get `apiKoinModule(...)` instead, which registers the services and modules with Koin.

## Call an operation

Each service interface has a suspend function for each operation, with typed parameters and the defaults of the contract. The result depends on the response:

- A typed response returns `ApiOperationResult<T>`. Its `value` is the decoded model, and its `response` has the status, headers, media type, and bytes.
- An operation with a binary response or none returns `ApiResponse`.

A call only succeeds with a status that the operation accepts, also when that is not a 2xx status. Cancelling the coroutine cancels the call.

## Observe errors

Every failed call throws an `ApiError`, and the client's shared `errors` flow publishes it once. `InvalidRequest`, `Transport`, and `Decoding` have the original exception as their `cause`, including one that your providers throw. A message channel that fails after it opened throws from `send` and `incoming` only.

`errors` keeps the latest 64 errors for a slow collector and drops older ones, so observing it never delays a call.

## Upload a file

A file operation accepts `ApiUploadSource.Bytes`, `ApiUploadSource.FileSource`, or `ApiUploadSource.ContentUri`:

```kotlin
val upload = ApiUploadSource.ContentUri(uri, context.contentResolver)
// Pass upload as the generated file operation's body argument.
```

The runtime streams files and content URIs, opens and closes each input stream, and supports a length that is not known. The app supplies the `ContentResolver`, and gets and keeps the permission for the URI. Uploads have an optional progress callback. Multipart parts support the same sources.

## Read an event stream

An [event stream](/docs/roundtrip-generator/documentation/event-streams/) returns a cold `Flow<XOperation.Event>`. `Event` is a sealed interface, with a data class for each event that carries `data`, and a data object for each event without.

- Collecting the flow opens the connection. An error before the first event throws the usual `ApiError` from `collect`. Cancelling the collector cancels the OkHttp call.
- Events that the operation does not declare are skipped. A payload that does not decode ends the flow with `ApiError.Decoding`, and a connection that drops with `ApiError.Transport`.
- A resumable operation takes an optional `lastEventId`, sent as `Last-Event-ID`, and returns `Flow<StreamMessage<Event>>`, whose `id` is the last event ID received. The client ignores `retry:` and never reconnects.
- The runtime reads the stream on `Dispatchers.IO`, without a library for server-sent events.

A stream that receives nothing for `eventStreamIdleTimeout`, 60 seconds by default, fails with `ApiError.Transport`. Keep-alive comments count, so a server must send one more often than that. There is no limit on the whole call, so a healthy stream can stay open. Pass `eventStreamIdleTimeout` to `createRestClient(...)` or `apiKoinModule(...)` to change it. It must be between one millisecond and `Int.MAX_VALUE` milliseconds (about 24.8 days), the range that OkHttp accepts, or `Duration.INFINITE` to disable it. A value that rounds down to zero is refused.

A `RestClient` of your own that is older than event streams still compiles without `stream`. Collecting a stream with it throws `UnsupportedOperationException`, because its `execute` returns a whole response.

## Use a message channel

A [message channel](/docs/roundtrip-generator/documentation/message-channels/) returns a `MessageChannel` once the server has accepted it. An error before that is an ordinary `ApiError`.

```kotlin
val channel = api.chat(roomId = "lobby", nickname = "ada")

channel.send(ChatOperation.ClientMessage.Say(ChatDraft(requestId = "r1", text = "hello")))
channel.incoming.collect { message ->
    if (message is ChatOperation.ServerMessage.Message) println(message.data.text)
}
```

Collect `incoming` once. It has the messages in the order in which they arrived, and completes when either side closes the channel with `1000`. `close()` does that. Messages wait in a buffer until you collect them, and a full buffer closes the channel with `1008`.

If the channel ends in another way, `incoming` and `send` throw an `ApiError.Transport`. Its cause is a `MessageChannelClosedException` with the close code. A lost connection has the code `1006`. These errors are not published in `errors`.

`send` also throws when OkHttp's queue of outgoing messages is full, which closes the channel with `1001`.

## Test with mocks

Set `generateMocks: true` to get mocks of the services, with suspend handlers, recorded calls, and `resetMock()`. The handlers of event streams do not suspend, and return the `Flow` of the operation. The option is off by default.
