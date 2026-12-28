package com.example.api

import com.example.api.showcase.websockets.ShowcaseWebSocketsChatClientMessage
import com.example.api.showcase.websockets.ShowcaseWebSocketsChatRequest
import com.example.api.showcase.websockets.ShowcaseWebSocketsChatServerMessage
import com.example.api.showcase.websockets.ShowcaseWebSocketsController
import com.example.api.showcase.websockets.ShowcaseWebSocketsService
import com.example.api.showcase.websockets.models.ChatMember
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.flowOf
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.assertThrows
import org.springframework.beans.factory.annotation.Value
import org.springframework.boot.SpringBootConfiguration
import org.springframework.boot.autoconfigure.EnableAutoConfiguration
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Import
import org.springframework.http.HttpStatus
import org.springframework.web.bind.annotation.ExceptionHandler
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.PathVariable
import org.springframework.web.bind.annotation.RequestBody
import org.springframework.web.bind.annotation.RequestMapping
import org.springframework.web.bind.annotation.RequestMethod
import org.springframework.web.bind.annotation.ResponseStatus
import org.springframework.web.bind.annotation.RestController
import org.springframework.web.bind.annotation.RestControllerAdvice
import java.net.URI
import java.net.http.HttpClient
import java.net.http.HttpRequest
import java.net.http.HttpResponse
import java.net.http.WebSocketHandshakeException
import java.util.concurrent.ExecutionException
import java.util.concurrent.TimeUnit

class UnknownRoom : RuntimeException()

class ExpiredToken : RuntimeException()

/** The showcase channel `GET /showcase/rooms/{room_id}/chat` next to operations and advice that an application may have. */
@SpringBootTest(
    classes = [MessageChannelRoutingHttpTest.App::class, MessageChannelRoutingHttpTest.OtherOperations::class],
    webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT,
)
class MessageChannelRoutingHttpTest {
    @Value("\${local.server.port}")
    var port: Int = 0

    @SpringBootConfiguration
    @EnableAutoConfiguration
    @Import(
        ShowcaseWebSocketsController::class,
        GeneratedMessageChannels::class,
        GeneratedSerializationConfiguration::class,
        Advice::class,
    )
    class App {
        @Bean
        fun security(): GeneratedSecurityMiddleware =
            object : GeneratedSecurityMiddleware {
                override suspend fun requireAuthorization(request: GeneratedSecurityRequest) {
                    if (request.request.getHeader("Authorization") == "Bearer expired") throw ExpiredToken()
                }

                override suspend fun authorizeOptional(request: GeneratedSecurityRequest) = Unit
            }

        @Bean
        fun service(): ShowcaseWebSocketsService =
            object : ShowcaseWebSocketsService {
                override suspend fun chat(
                    request: ShowcaseWebSocketsChatRequest,
                    incoming: Flow<ShowcaseWebSocketsChatClientMessage>,
                ): Flow<ShowcaseWebSocketsChatServerMessage> {
                    if (request.roomId == "unknown") throw UnknownRoom()
                    return flowOf(ShowcaseWebSocketsChatServerMessage.MemberTyping(ChatMember(request.roomId)))
                }
            }
    }

    @RestControllerAdvice
    class Advice {
        @ExceptionHandler
        @ResponseStatus(HttpStatus.NOT_FOUND)
        fun unknownRoom(exception: UnknownRoom) = "no such room"

        @ExceptionHandler
        @ResponseStatus(HttpStatus.FORBIDDEN)
        fun expiredToken(exception: ExpiredToken) = "token expired"
    }

    @RestController
    class OtherOperations {
        @RequestMapping(
            "/showcase/rooms/{id}/chat",
            method = [RequestMethod.POST, RequestMethod.PUT, RequestMethod.PATCH, RequestMethod.DELETE],
        )
        fun change(
            @PathVariable id: String,
            @RequestBody(required = false) body: String?,
        ) = "changed $id: $body"

        @GetMapping("/showcase/rooms/general-meeting/{page}")
        fun page(
            @PathVariable page: String,
        ) = "page $page"
    }

    private fun chat(
        room: String,
        token: String = "good",
        origin: String? = null,
    ): String {
        val recorder = MessageChannelHttpTest.Recorder()
        val builder = HttpClient.newHttpClient().newWebSocketBuilder().header("Authorization", "Bearer $token")
        origin?.let { builder.header("Origin", it) }
        builder.buildAsync(URI("ws://localhost:$port/showcase/rooms/$room/chat"), recorder).get(STUCK_AFTER_SECONDS, TimeUnit.SECONDS)
        return recorder.next()
    }

    private fun send(
        method: String,
        path: String,
        body: String? = null,
    ): HttpResponse<String> {
        val publisher = body?.let { HttpRequest.BodyPublishers.ofString(it) } ?: HttpRequest.BodyPublishers.noBody()
        val request = HttpRequest.newBuilder(URI("http://localhost:$port/showcase/rooms/$path")).method(method, publisher).build()
        return HttpClient.newHttpClient().send(request, HttpResponse.BodyHandlers.ofString())
    }

    @Test
    fun handshakesReachTheChannelWhateverOtherOperationsMatchItsPath() {
        assertEquals("""{"type":"member_typing","data":{"nickname":"lobby"}}""", chat("lobby"))
        assertEquals("""{"type":"member_typing","data":{"nickname":"general-meeting"}}""", chat("general-meeting"))
        assertEquals("""{"type":"member_typing","data":{"nickname":"lobby"}}""", chat("lobby", origin = "https://elsewhere.example"))
    }

    @Test
    fun otherOperationsOnThePathOfAChannelStillWork() {
        for (method in listOf("POST", "PUT", "PATCH", "DELETE")) {
            assertEquals("changed lobby: hello", send(method, "lobby/chat", "hello").body(), method)
        }
        assertEquals("page 2", send("GET", "general-meeting/2").body())
    }

    @Test
    fun aPlainGetAnswers426NextToOtherOperations() {
        val response = send("GET", "lobby/chat")

        assertEquals(426, response.statusCode())
        assertEquals("websocket", response.headers().firstValue("Upgrade").orElse(null))
    }

    @Test
    fun exceptionsBeforeTheUpgradeReachTheAdviceOfTheApplication() {
        fun refusal(connect: () -> Unit) =
            (assertThrows<ExecutionException> { connect() }.cause as WebSocketHandshakeException).response.statusCode()

        assertEquals(404, refusal { chat("unknown") })
        assertEquals(403, refusal { chat("lobby", token = "expired") })
    }
}

/** An application may also serve an ordinary `GET` on the path of a channel. */
@SpringBootTest(
    classes = [MessageChannelRoutingHttpTest.App::class, MessageChannelNextToGetHttpTest.History::class],
    webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT,
)
class MessageChannelNextToGetHttpTest {
    @Value("\${local.server.port}")
    var port: Int = 0

    @RestController
    class History {
        @GetMapping("/showcase/rooms/{id}/chat")
        fun history(
            @PathVariable id: String,
        ) = "history of $id"
    }

    @Test
    fun handshakesOpenTheChannelAndOtherRequestsReachTheOperation() {
        val path = "localhost:$port/showcase/rooms/lobby/chat"
        val recorder = MessageChannelHttpTest.Recorder()
        val client = HttpClient.newHttpClient()
        client.newWebSocketBuilder().header("Authorization", "Bearer good").buildAsync(URI("ws://$path"), recorder).get(STUCK_AFTER_SECONDS, TimeUnit.SECONDS)
        assertEquals("""{"type":"member_typing","data":{"nickname":"lobby"}}""", recorder.next())

        val response = client.send(HttpRequest.newBuilder(URI("http://$path")).build(), HttpResponse.BodyHandlers.ofString())
        assertEquals("history of lobby", response.body())
    }
}
