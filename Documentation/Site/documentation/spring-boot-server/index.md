---
title: "Generate a Spring Boot server"
description: "Write controllers, models, and service interfaces in Kotlin, and implement the services as Spring beans."
group: Guides
order: 10
---

# Generate a Spring Boot server

The generator writes controllers, request types, models, and an interface for each service. You implement the interfaces as Spring beans.

```swift
import Foundation
import GeneratorModels
import KotlinSpringBootGenerator

let status = ApiService(name: "Status", operations: [
    .get(name: "get", path: .relative("/status"))
])
let package = ApiPackage(
    name: "Example",
    targetDirUrl: URL(fileURLWithPath: "../spring-server"),
    modules: [ApiModule(name: "Meta", definitions: [status])]
)

try KotlinSpringBootApiPackageGenerator(
    package: package,
    options: KotlinSpringBootGeneratorOptions(
        basePackage: "com.example.api",
        applicationName: "ExampleApiApplication",
        gradle: KotlinSpringBootGradleOptions(
            projectName: "example-api",
            group: "com.example",
            version: "1.0.0"
        ),
        generateApplication: true,
        generateRuntime: true
    )
).write()
```

This writes a Gradle project with the runtime files and, unless you turn it off, the entry point of the application.

## Runtime dependencies

The version catalog of the project declares these libraries, and `KotlinSpringBootGradleOptions` has their versions:

| Library | When |
| --- | --- |
| `spring-boot-starter-web` | Always |
| `spring-boot-starter-websocket` | Only with [message channels](#serve-a-message-channel) |
| kotlinx.serialization, kotlinx-datetime, kotlinx-coroutines-reactor, kotlin-reflect | Always |

The project uses Spring Boot 4.2.1, Kotlin 2.4.21 (the version that its BOM manages), and a JDK 25 toolchain. It imports the Spring Boot BOM with Gradle's own `platform(...)` instead of the `io.spring.dependency-management` plugin. That way, the BOM does not change the Kotlin compiler that ktlint runs on.

## Add controllers to an existing service

Start with `KotlinSpringBootGeneratorOptions.existingProject(basePackage: "com.example.api")`. Then:

- Generate into a module or source root that clearly belongs to the generator.
- Pass `generateApplication: false` in the full initializer when your app has its own `@SpringBootApplication`. The factory above already does.
- Keep the package names stable, because generated imports come from `basePackage`.
- Use JDK 25, as generated projects do. Event streams and message channels need virtual threads. These do not compile before JDK 21, and can still hold a platform thread while a send blocks before JDK 24.
- Let path parameters contain slashes, as [below](#slashes-in-path-parameters), and queries [brackets](#brackets-in-queries).
- Add `spring-boot-starter-websocket` yourself if the contract has message channels.

## Implement a service

Write a Spring bean that implements the generated interface, outside the generated paths. Until you do, a generated `NotImplemented…` `@Fallback` bean answers the operations of that service with `501`.

## Check credentials

Controllers call `requireAuthorization` on your `GeneratedSecurityMiddleware` bean for `.secured` operations and `authorizeOptional` for `.optional` ones, before the service. Throw a `ResponseStatusException(HttpStatus.UNAUTHORIZED)` to reject a request. As soon as the package has such an operation, the application does not start until you declare that bean:

```kotlin
@Component
class TokenSecurity : GeneratedSecurityMiddleware {
    override suspend fun requireAuthorization(request: GeneratedSecurityRequest) { /* verify request.request.getHeader("Authorization") */ }

    override suspend fun authorizeOptional(request: GeneratedSecurityRequest) { /* verify a token when there is one */ }
}
```

Without an `Authorization` header, your middleware chooses the response. If it accepts the request anyway, the controller answers `400`, because the service request needs the header.

The generated `GeneratedSecurityInterceptor` runs the middleware before Spring binds the parameters and body, so a client without valid credentials cannot tell a malformed request from a valid one. It blocks the request thread until the middleware returns. Component scanning registers it. An application that does not have it, such as one that imports the controllers one by one, is still protected: the controller then runs the middleware itself, after binding.

Two answers still come before the middleware. A request that matches no route gets Spring's `404`, `405`, `406` or `415`. A multipart body is parsed first, unless you set `spring.servlet.multipart.resolve-lazily=true`, which also avoids storing the uploads of rejected requests.

`AllowAllGeneratedSecurityMiddleware` accepts every request. Declare it as a bean yourself only when something in front of the application, such as Spring Security, already authenticates requests, or in tests.

## Read and write JSON bodies

Controllers read and write the bodies of `.json` operations with kotlinx.serialization themselves, not through Spring's message converters. So a whole body of any type, such as a string, binary data, or a list of dates, has the same JSON as a model property of that type, whatever converters the application configures.

- A malformed body answers `400`. It throws Spring's `HttpMessageNotReadableException`, which your own `@ExceptionHandler` can handle. An exception of the service keeps its usual response, `500` unless you map it.
- A type you map with `KotlinSpringBootTypeMapping` needs a kotlinx serializer when an operation uses it as a body, as it already does inside a model.
- `GeneratedSerializationConfiguration` registers a converter for generated models. Generated controllers do not use it; it lets your own controllers read and return those models.

## Slashes in path parameters

Clients send a `/` or `\` inside a path parameter as `%2F` or `%5C`. Tomcat answers such a request with its own `400` page unless its connector lets them through. The generated application entry point configures that. An application with its own entry point has to do it itself, or operations and message channels never receive those values:

```kotlin
@Configuration
class EncodedSlashes {
    @Bean
    fun encodedSlashesInPaths() =
        TomcatConnectorCustomizer { connector ->
            connector.encodedSolidusHandling = EncodedSolidusHandling.PASS_THROUGH.value
            connector.encodedReverseSolidusHandling = EncodedSolidusHandling.PASS_THROUGH.value
        }
}
```

`TomcatConnectorCustomizer` is in `org.springframework.boot.tomcat`, and `EncodedSolidusHandling` in `org.apache.tomcat.util.buf`. Use `PASS_THROUGH` rather than `DECODE`, so that an encoded slash never separates path segments. The setting applies to every path of the application.

Spring Security's firewall also refuses these requests by default. If you use it, declare a `StrictHttpFirewall` bean with `setAllowUrlEncodedSlash(true)` and `setAllowBackSlash(true)`. A proxy in front of the application must forward the path without decoding it.

## Brackets in queries

Many clients send the brackets of a query such as `?filter[name]=a` without encoding them, and Tomcat answers such a request with its own `400` page. The generated `main` lets them through. An application with a `main` of its own does it with one of Spring Boot's properties:

```properties
server.tomcat.relaxed-query-chars=[,]
```

The value is a list with a comma between the characters. If you set the property for other characters, keep the brackets in it, because your value replaces the generated one.

## Send an event stream

An [event stream](/docs/roundtrip-generator/documentation/event-streams/) has a `@Serializable` sealed interface, named after the operation with `Event` at the end. An event with data is a data class with a `data` property, one without is a data object, and each `@SerialName` is the name that is sent. The service returns a `Flow` of the events, which the controller sends with an `SseEmitter` on Spring MVC:

```kotlin
override suspend fun generateReport(request: ShowcaseEventStreamsGenerateReportRequest) =
    GeneratedResponse(flowOf(ShowcaseEventStreamsGenerateReportEvent.Progress(ReportProgress(50.0))))
```

A resumable operation returns `Flow<StreamMessage<Event>>`, so that the service can set the `id` of each event. Its request has the `Last-Event-ID` header as `lastEventId`.

- Errors thrown by the suspending service function, security failures and unexpected statuses happen before the stream starts and keep their usual responses. Errors thrown by the `Flow`, a timeout inside it (`withTimeout`) included, and events that fail to encode, abort the connection. The Swift client on Apple platforms [does not see that](/docs/roundtrip-generator/documentation/event-streams/#streams-that-are-cut-off), so end a finite stream with an event of its own.
- Streams never hit `spring.mvc.async.request-timeout`: the emitter has no timeout. A `: keep-alive` comment is written every `generated.event-streams.keep-alive-interval` (default `15s`, any Spring `Duration` value).
- A client disconnect is detected on the next write, at the latest at the next keep-alive, and cancels the collection of the `Flow`.
- A client that stops reading holds up only its own stream, because each stream is collected on its own virtual thread. A write that makes no progress within the web server's limit ends the connection and cancels the collection of the `Flow`. On Tomcat, the limit is `server.tomcat.connection-timeout` (default `60s`), which also limits how long Tomcat waits for request data.
- Open streams end when the application stops, so graceful shutdown does not wait for them. So do streams that open while it stops.
- Generation rejects an event whose class would have the name of its event interface.

## Serve a message channel

A [message channel](/docs/roundtrip-generator/documentation/message-channels/) has two `@Serializable` sealed interfaces, named after the operation with `ClientMessage` and `ServerMessage` at the end, in the same form as events. The service receives the request and the client messages, and returns a `Flow` of server messages:

```kotlin
override suspend fun chat(
    request: ShowcaseWebSocketsChatRequest,
    incoming: Flow<ShowcaseWebSocketsChatClientMessage>,
): Flow<ShowcaseWebSocketsChatServerMessage> =
    incoming.map { ShowcaseWebSocketsChatServerMessage.MemberTyping(ChatMember(request.nickname ?: "anonymous")) }
```

The controller registers each channel with spring-websocket. It stays on Spring MVC, without STOMP or WebFlux.

### Before the channel opens

- A WebSocket handshake reaches the channel whatever other operations match its path. A `GET` that is not a handshake gets `426 Upgrade Required`, unless a `GET` operation has the same path and serves it.
- Security, parameter parsing and the service function run before the upgrade, so their errors keep their usual HTTP responses, including those of the application's `@RestControllerAdvice`. Consume `incoming` inside the returned `Flow`, never before returning: the upgrade happens only once the function returns.
- Header parameters and `Authorization` fall back to the `roundtrip.header.<name>.<value>` subprotocol entries that browsers send, and a header the request really carries wins. [Reserved headers](/docs/roundtrip-generator/documentation/message-channels/#headers-in-a-browser) are ignored. The server selects the `roundtrip` subprotocol when offered. Channels accept handshakes from any origin, because credentials travel in headers rather than cookies.

### While the channel is open

- A received message is limited to `generated.message-channels.max-message-size` (default `1MB`, any Spring `DataSize`), measured in UTF-8 bytes, and closes with `1009` beyond. Up to `generated.message-channels.incoming-buffer-size` received messages (default `64`) wait for the service to consume them, and a full buffer closes with `1008`. A service may stop collecting `incoming` while its `Flow` keeps sending: the channel stays open and drops the messages that follow.
- The server pings every `generated.message-channels.ping-interval` (default `15s`) and closes with `1001` a connection that has not answered the previous ping.
- A client that stops reading holds up only its own channel, because each channel runs on its own virtual threads. A message that cannot be sent within `generated.message-channels.send-timeout` (default `20s`) ends the connection and cancels the collection of the `Flow`. The setting applies to Tomcat; other web servers use their own limit.

Messages that the operation does not declare are skipped. The channel closes with these codes:

| Code | Cause |
| --- | --- |
| `1000` | The `Flow` completed. |
| `1001` | The client did not answer the previous ping, or the application stops. |
| `1003` | A binary message arrived. |
| `1007` | A message is malformed, or its data does not decode. |
| `1008` | The incoming buffer is full. |
| `1009` | A message is larger than the limit. |
| `1011` | The `Flow` threw, also because of a timeout inside it (`withTimeout`), or a server message can't be encoded. |

A client that closes or disconnects completes `incoming` and cancels the collection of the `Flow`.

When the application stops, channels that are open or opening close with `1001`. The application waits for that before it stops the web server, but no longer than 5 seconds. Handshakes that arrive in the meantime get a `503` response.
