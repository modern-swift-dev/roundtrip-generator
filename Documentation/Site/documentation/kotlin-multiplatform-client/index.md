---
title: "Generate a Kotlin Multiplatform client"
description: "Write a Ktor client for Android and iOS, with an optional Koin module and mocks."
group: Guides
order: 5
---

# Generate a Kotlin Multiplatform client

This client shares its code between Android and iOS. For an app that is only for Android, [the Android client](/docs/roundtrip-generator/documentation/android-client/) uses Retrofit and OkHttp instead.

```swift
import Foundation
import GeneratorModels
import KotlinApiGenerator

let status = ApiService(name: "Status", operations: [
    .get(name: "get", path: .relative("/status"))
])
let package = ApiPackage(
    name: "Example",
    targetDirUrl: URL(fileURLWithPath: "../kotlin-api"),
    modules: [ApiModule(name: "Meta", definitions: [status])]
)

try KotlinApiPackageGenerator(
    package: package,
    options: KotlinGeneratorOptions(
        basePackage: "com.example.api",
        gradle: KotlinGradleOptions(
            projectName: "example-api",
            moduleName: "generated-api",
            namespace: "com.example.api",
            group: "com.example",
            version: "1.0.0"
        ),
        generateRuntime: true,
        generateKoinModule: true
    )
).write()
```

Without other options, this writes a Gradle project with a module `generated-api`. Its sources are in `generated-api/src/commonMain/kotlin`: runtime files, models, operations, services, and a Koin module.

You can use the project in three ways:

- Publish the module to your internal Maven repository.
- Include the project in the Gradle build of an app.
- Generate into a module directory of a monorepo, and add it to your root `settings.gradle.kts`.

To write only sources into a module that you own, see [Add generated code to an existing project](/docs/roundtrip-generator/documentation/existing-projects/). Use `KotlinGradleOptions(overwritePolicy: .neverOverwriteExisting)` if generation should fail instead of replacing files.

## Runtime dependencies

The generated Gradle project declares these libraries, and `KotlinGradleOptions` has the version of each:

| Library | Used for |
| --- | --- |
| Ktor client core | Requests, event streams, and WebSockets |
| Ktor OkHttp engine | HTTP on Android |
| Ktor Darwin engine | HTTP on iOS |
| kotlinx.serialization, kotlinx-datetime, kotlinx-coroutines | JSON, dates, and asynchronous calls |
| Koin | The Koin module |
| KMP-NativeCoroutines | Calls from Swift |

An app needs no other dependency for the types in the client's public API. The project passes on Ktor's client core, coroutines, datetime, serialization, and Koin.

## Platforms

The project builds for Android and for iOS. The `iosArm64` and `iosSimulatorArm64` targets each build a framework that Swift imports as `Api`. `KotlinGradleOptions(iosFrameworkName:)` renames it. The name must be an ASCII identifier. Frameworks link only on macOS with Xcode.

With `.existingProject(...)`, your project declares its own targets.

## JSON bodies

`KtorRestClient` and `apiKoinModule` decode response bodies with `JsonBodyCodec` unless given another `BodyCodec`. It decodes JSON with the serializer in the operation's `ApiResponseType` and a `Json { ignoreUnknownKeys = true }`; pass `JsonBodyCodec(json = …)` to decode with another `Json`.

`KtorRestClient` encodes JSON request bodies itself, so an `HttpClient` without plugins is enough and a `ContentNegotiation` plugin has no effect on them. An unset `.omittable` property is left out of request bodies and channel messages, and an `.optional` property that is `null` is sent as `null`.

## Test with mocks

Set `generateMocks: true` to write `ApiModulesMocks.kt` into the `testing` package below the base package. It has a mock of every service, such as `CatalogProductsApiMock`, that records its calls and answers through a handler. A handler throws until the test sets it. Event-stream handlers do not suspend and return the operation's `Flow`. Message-channel handlers return a `TestMessageChannel`, which records the client messages in `sent` and plays the server's side with `emit` and `close`. `ApiModulesMocks` creates all mocks in `setUp()`, resets them in `tearDown()`, and passes them to the generated `ApiModules`:

```kotlin
val mocks = ApiModulesMocks().apply { setUp() }
mocks.catalogProductsApi.getHandler = { throw ApiError.InvalidUrl }

val viewModel = ProductViewModel(mocks.apiModules)
```

The mocks are part of the module's main sources, so that tests of other modules can use them. The option is off by default.

## Observe errors

Every `ApiError` a call throws is also published once on the client's shared `errors` flow. These are the failures the generated runtime detects: a missing API key, an invalid path value or header value, a missing next page, a missing required part, and an unexpected status. `errors` keeps the latest 64 errors for a slow collector and drops older ones, so observing it never delays a call. Failures of the Ktor engine, of your providers and of the `BodyCodec` reach the caller as their own exceptions and are not published.

## Test against a real server

The standalone project also configures Android host tests (`withHostTest {}`) with kotlin-test, kotlinx-coroutines-test and a Ktor CIO server, so handwritten tests in `generated-api/src/androidHostTest/kotlin` can exercise the client over real HTTP. Generation never overwrites those files because they have no managed header.

## Read an event stream

An [event stream](/docs/roundtrip-generator/documentation/event-streams/) becomes a sealed `Event` interface in the operation object, such as `GenerateReportOperation.Event`. An event with data is a data class with a `data` property, and one without is a data object. Each has the event's name in generated code. Generation fails if one of them would be named `Event`, like the interface.

The service function does not suspend. It returns a cold `Flow`:

```kotlin
fun generateReport(request: GenerateReportOperation.Request): Flow<GenerateReportOperation.Event>
fun watchNotifications(request: WatchNotificationsOperation.Request): Flow<StreamMessage<WatchNotificationsOperation.Event>>
```

- The request starts when the flow is collected, including API key resolution, and cancelling the collector closes the connection.
- A status outside the acceptable statuses throws `ApiError.UnexpectedStatusCode` from `collect` and is also published on `errors`, like other operations. Its `response` holds the status, headers and body the server sent.
- Event data is decoded with the client's `BodyCodec`, using the event's `ApiResponseType`. A declared event that fails to decode ends the flow with the codec's exception; an undeclared event name is skipped.
- A transport failure after the first event ends the flow with the engine's exception. The Darwin engine may [not see one](/docs/roundtrip-generator/documentation/event-streams/#streams-that-are-cut-off).
- Resumable operations add `lastEventId: String? = null` to the request, sent as `Last-Event-ID`, and emit `StreamMessage(event, id)`, where `id` is the last event ID the server sent, carried forward. The client never reconnects on its own and ignores `retry:`.

### Detect a stream that stopped

A stream fails with Ktor's `SocketTimeoutException` when its headers or its next bytes do not arrive within `eventStreamIdleTimeout`, a `kotlin.time.Duration` of 60 seconds by default. Keep-alive comments count, so a server that sends them more often keeps the stream open.

Change the timeout with the `eventStreamIdleTimeout` parameter of `KtorRestClient` or `apiKoinModule`. It must be at least one millisecond, and `Duration.INFINITE` disables it.

The runtime measures the time itself, with a timer for the headers and `withTimeoutOrNull` around each read, because not every engine supports socket timeouts. Requests for streams turn off Ktor's request and socket timeouts, and need no `HttpTimeout` plugin. OkHttp's own read timeout of 10 seconds would otherwise close a stream between two keep-alive comments.

### How the runtime reads streams

- The runtime reads `text/event-stream` itself (`ServerSentEventParser`), and passes events through a `channelFlow` without a buffer. Ktor runs the block of a streaming response on the dispatcher of the engine on native and JS, and on the JVM with `-Dio.ktor.client.statement.useEngineDispatcher=true`. This is the default from Ktor 4. A plain `flow` must not emit there. The host tests of the standalone project set that property, so they cover the native path.
- A `RestClient` of your own that is older than event streams still compiles, because `eventStream` has a default implementation. Collecting a stream with it fails with an `UnsupportedOperationException`. `KtorRestClient` implements it.
- These engines were checked to deliver events one by one, and to close the connection when the collector stops early: OkHttp and CIO on the JVM, Darwin and CIO on macOS, and Darwin on the iOS simulator. That was with Ktor 3.5.0. Other engines were not checked.

## Use a message channel

A [message channel](/docs/roundtrip-generator/documentation/message-channels/) returns a `MessageChannel` once the server has accepted it. An error before that is an ordinary `ApiError`.

```kotlin
val channel = api.chat(ChatOperation.Request(roomId = "lobby", nickname = "ada"))

channel.send(ChatOperation.ClientMessage.Say(ChatDraft(requestId = "r1", text = "hello")))
channel.incoming.collect { message ->
    if (message is ChatOperation.ServerMessage.Message) println(message.data.text)
}
```

Collect `incoming` once. It has the messages in the order in which they arrived, and completes when either side closes the channel with `1000`. `close()` does that. Messages wait in a buffer until you collect them, and a full buffer closes the channel with `1008`.

If the channel ends in another way, `incoming` fails, and `send` throws, with a `MessageChannelClosedException` that has the close code. A lost connection has the code `1006`.

The app owns the `HttpClient` it passes to `KtorRestClient`, and closing it also ends the client's message channels: `incoming` and `send` throw a `MessageChannelClosedException` with code `1006`, and opening another channel fails the same way.

## Names that Swift sees

Kotlin/Native exports each class under its simple name, and adds underscores to later classes with the same name. A new operation could then rename existing types in Swift. To prevent that, generated types set their own Swift name with `@ObjCName`, which starts with their module and service:

| Kotlin declaration | Swift name |
| --- | --- |
| `com.example.api.catalog.products.GetOperation` | `CatalogProductsGetOperation` |
| `com.example.api.catalog.products.models.Product` | `CatalogProductsProduct` |
| `com.example.api.catalog.shared.ProductCategory` (a module's shared model) | `CatalogProductCategory` |
| `com.example.api.AuditStamp` (a package-level model) | `AuditStamp` |
| `CatalogProductsApi`, `CatalogProductsApiService`, `CatalogApiModule`, `ApiModules` | unchanged |

Nested types follow the type that contains them, such as `CatalogProductsGetOperation.Request`. Files that set a Swift name opt in to `ExperimentalObjCName` themselves.

### Two types with one Swift name

Generation fails, and names both types. An example is the shared model `OrdersItem` of the module `Shop`, and the model `Item` of its service `Orders`. Rename one of them.

### Two clients in one framework

`KotlinGeneratorOptions(objCNamePrefix:)` puts a prefix in front of all these names, also of the unchanged ones. Use it for a client next to another one, such as the client of [an older API major](/docs/roundtrip-generator/documentation/api-majors/#use-two-majors-in-one-app). Runtime types, and the file classes of top-level functions such as `ApiKoinModuleKt`, keep their Kotlin names. So only one client in a framework should generate a runtime and a Koin module.

### Functions with one name

Kotlin/Native also adds underscores to a function when another interface has one with the same selector and other parameter types, such as `get(request:)` in every service. One class could implement both interfaces. In a generated client, each interface has a class of its own, so the framework sets the binary option `objcExportIgnoreInterfaceMethodCollisions`, and functions keep their names. With `.existingProject(...)`, set the option on your own framework. A class of yours that implements two of these interfaces would then clash in Objective-C.

## Call the client from Swift

The functions of the services, and the `errors` flows of `RestClient` and `ApiModules`, have the annotation `@NativeCoroutines`. Swift calls them through KMP-NativeCoroutines. Other suspend functions of the runtime are for the generated services. They have `@NativeCoroutinesIgnore`, so that the iOS build has no warnings about them.

Swift can't implement suspend functions of Kotlin, such as those of `ApiKeyProvider`, `BaseUrlProvider`, and `DefaultHttpHeaderProvider`. It also can't leave out arguments that have defaults. So the runtime has two implementations of each provider: `Static…` returns a fixed value, and `Block…` runs a Swift closure for each request. The closure calls `complete(…)` of its completion once, from any thread.

`KtorRestClient(baseUrlProvider:apiKeyProvider:defaultHttpHeaderProvider:)` creates a client with the default Ktor engine of the platform, which is Darwin on iOS:

<!-- not compiled: it needs the iOS framework of the Kotlin sample. samples/kotlin/swift/ApiUsage.swift has the same calls. -->
```swift
let client = KtorRestClient(
    baseUrlProvider: StaticBaseUrlProvider(baseUrl: "https://api.example.com"),
    apiKeyProvider: BlockApiKeyProvider { completion in
        Task { completion.complete(apiKey: await tokens.current()) }
    },
    defaultHttpHeaderProvider: StaticDefaultHttpHeaderProvider(headers: [:])
)
let products = CatalogProductsApiService(client: client)
```

A closure that never calls `complete` leaves the request waiting until it is cancelled. [`ApiUsage.swift`](https://github.com/modern-swift-dev/roundtrip-generator/blob/main/samples/kotlin/swift/ApiUsage.swift) in the repository shows more calls.
