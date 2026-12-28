package com.example.api

import com.example.api.showcase.websockets.ChatOperation
import com.example.api.showcase.websockets.ShowcaseWebSocketsApiService
import com.example.api.showcase.websockets.models.ChatDraft
import com.example.api.showcase.websockets.models.ChatMember
import com.example.api.showcase.websockets.models.ChatReceipt
import com.example.api.showcase.websockets.models.ChatRejection
import io.ktor.client.HttpClient
import io.ktor.client.engine.okhttp.OkHttp
import io.ktor.http.HttpStatusCode
import io.ktor.server.application.ApplicationCallPipeline
import io.ktor.server.application.call
import io.ktor.server.application.install
import io.ktor.server.cio.CIO
import io.ktor.server.engine.EmbeddedServer
import io.ktor.server.engine.embeddedServer
import io.ktor.server.request.path
import io.ktor.server.response.respond
import io.ktor.server.routing.routing
import io.ktor.server.websocket.DefaultWebSocketServerSession
import io.ktor.server.websocket.WebSockets
import io.ktor.server.websocket.webSocket
import io.ktor.websocket.CloseReason
import io.ktor.websocket.Frame
import io.ktor.websocket.close
import io.ktor.websocket.readText
import io.ktor.websocket.send
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.CoroutineStart
import kotlinx.coroutines.Deferred
import kotlinx.coroutines.coroutineScope
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.flow.take
import kotlinx.coroutines.flow.toList
import kotlinx.coroutines.launch
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.withTimeout
import kotlinx.serialization.KSerializer
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonObjectBuilder
import kotlinx.serialization.json.buildJsonObject
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import kotlinx.serialization.json.put
import kotlinx.serialization.json.putJsonObject
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertIs
import kotlin.test.assertNotNull
import kotlin.time.Duration.Companion.seconds
import kotlin.time.Instant
import java.util.concurrent.CopyOnWriteArrayList

/** Exercises generated message-channel clients against a real local WebSocket server. */
class MessageChannelTest {
    @Test
    fun sayIsAcceptedThenPostedWithTheNicknameAndTheHandshakeCarriesHeaders() {
        val handshake = CompletableDeferred<Map<String, String?>>()
        withServer(chat = {
            handshake.complete(
                mapOf(
                    "room" to call.parameters["room_id"],
                    "authorization" to call.request.headers["Authorization"],
                    "clientVersion" to call.request.headers["X-Client-Version"],
                ),
            )
            showcaseChat()
        }) { api, _ ->
            val channel = api.chat(ChatOperation.Request(roomId = "lobby", nickname = "ada", clientVersion = "2.1"))
            channel.send(ChatOperation.ClientMessage.Say(ChatDraft(requestId = "r1", text = "hello")))

            val (accepted, posted) = channel.incoming.take(2).toList()
            val receipt = assertIs<ChatOperation.ServerMessage.Accepted>(accepted).data
            val message = assertIs<ChatOperation.ServerMessage.Message>(posted).data
            assertEquals("r1", receipt.requestId)
            assertEquals(receipt.messageId, message.messageId)
            assertEquals("ada", message.author)
            assertEquals("hello", message.text)
            assertEquals(SENT_AT, message.sentAt)
            assertEquals(mapOf("room" to "lobby", "authorization" to "Bearer test", "clientVersion" to "2.1"), handshake.await())
            channel.close()
        }
    }

    @Test
    fun blankTextIsRejectedAndTypingIsAnnouncedAsAnonymous() =
        withServer { api, _ ->
            val channel = api.chat(ChatOperation.Request(roomId = "lobby"))
            channel.send(ChatOperation.ClientMessage.Say(ChatDraft(requestId = "r1", text = " ")))
            channel.send(ChatOperation.ClientMessage.Typing)

            assertEquals(
                listOf(
                    ChatOperation.ServerMessage.Rejected(ChatRejection(requestId = "r1", reason = "blank text")),
                    ChatOperation.ServerMessage.MemberTyping(ChatMember(nickname = "anonymous")),
                ),
                channel.incoming.take(2).toList(),
            )
            channel.close()
        }

    @Test
    fun aServerCloseWith1000EndsIterationNormallyAndLaterSendsThrow() =
        withServer { api, _ ->
            val channel = api.chat(ChatOperation.Request(roomId = "lobby"))
            channel.send(ChatOperation.ClientMessage.Say(ChatDraft(requestId = "r1", text = "/close")))

            assertEquals(listOf<ChatOperation.ServerMessage>(ChatOperation.ServerMessage.RoomClosing), channel.incoming.toList())
            val failure = assertFailsWith<MessageChannelClosedException> { channel.send(ChatOperation.ClientMessage.Typing) }
            assertEquals(1000, failure.code)
        }

    @Test
    fun closeSends1000AndEndsIteration() {
        val serverClose = CompletableDeferred<Deferred<CloseReason?>>()
        withServer(chat = {
            serverClose.complete(closeReason)
            showcaseChat()
        }) { api, _ ->
            val channel = api.chat(ChatOperation.Request(roomId = "lobby"))
            channel.close()

            assertEquals(emptyList(), channel.incoming.toList())
            assertEquals(1000.toShort(), serverClose.await().await()?.code)
            assertEquals(1000, assertFailsWith<MessageChannelClosedException> { channel.send(ChatOperation.ClientMessage.Typing) }.code)
        }
    }

    @Test
    fun concurrentSendsGoOutInTheOrderTheyWereMade() {
        val received = CopyOnWriteArrayList<String>()
        val allReceived = CompletableDeferred<Unit>()
        withServer(chat = {
            for (frame in incoming) {
                val data = Json.parseToJsonElement((frame as Frame.Text).readText()).jsonObject["data"]!!.jsonObject
                received += data["request_id"]!!.jsonPrimitive.content
                if (received.size == 50) allReceived.complete(Unit)
            }
        }) { api, _ ->
            val channel = api.chat(ChatOperation.Request(roomId = "lobby"))
            coroutineScope {
                repeat(50) { index ->
                    launch { channel.send(ChatOperation.ClientMessage.Say(ChatDraft(requestId = "$index", text = "hi"))) }
                }
            }

            allReceived.await()
            assertEquals((0 until 50).map { "$it" }, received.toList())
            channel.close()
        }
    }

    @Test
    fun aRefusedHandshakeThrowsTheStatusErrorAndReportsIt() =
        withServer(apiKey = "Bearer wrong") { api, client ->
            coroutineScope {
                val reported = CompletableDeferred<ApiError>()
                val errors = launch(start = CoroutineStart.UNDISPATCHED) { client.errors.collect { reported.complete(it) } }

                val error = assertFailsWith<ApiError.UnexpectedStatusCode> { api.chat(ChatOperation.Request(roomId = "lobby")) }

                assertEquals(401, error.statusCode)
                assertEquals(401, error.response?.statusCode)
                assertEquals(error, reported.await())
                errors.cancel()
            }
        }

    @Test
    fun ktorReportsTheStatusOfARefusedHandshakeOnlyFor401() =
        withServer(refusal = HttpStatusCode.Forbidden) { api, _ ->
            // Ktor's OkHttp and Darwin engines drop the status of a refused handshake other than 401,
            // so the call fails with the engine's transport error instead of ApiError.UnexpectedStatusCode.
            val failure = assertFailsWith<java.net.ProtocolException> { api.chat(ChatOperation.Request(roomId = "lobby")) }

            assertEquals("Expected HTTP 101 response but was '403 Forbidden'", failure.message)
        }

    @Test
    fun aMissingApiKeyThrowsBeforeConnecting() =
        withServer(apiKey = null) { api, _ ->
            assertFailsWith<ApiError.ApiKeyRequired> { api.chat(ChatOperation.Request(roomId = "lobby")) }
        }

    @Test
    fun undeclaredMessageTypesAreSkipped() =
        withServer(chat = {
            send("""{"type":"added_later","data":{"anything":true}}""")
            send("""{"type":"room_closing","data":null}""")
            close(CloseReason(1000, ""))
        }) { api, _ ->
            val channel = api.chat(ChatOperation.Request(roomId = "lobby"))

            assertEquals(listOf<ChatOperation.ServerMessage>(ChatOperation.ServerMessage.RoomClosing), channel.incoming.toList())
        }

    @Test
    fun undecodableDeclaredDataFailsIterationAndClosesWith1007() =
        assertServerMessageClosesWith(1007, Frame.Text("""{"type":"accepted","data":{"request_id":"r1"}}"""))

    @Test
    fun aMessageThatIsNotAnObjectWithAStringTypeClosesWith1007() {
        assertServerMessageClosesWith(1007, Frame.Text("""["accepted"]"""))
        assertServerMessageClosesWith(1007, Frame.Text("""{"type":7}"""))
        assertServerMessageClosesWith(1007, Frame.Text("not json"))
    }

    @Test
    fun aBinaryMessageFailsIterationAndClosesWith1003() = assertServerMessageClosesWith(1003, Frame.Binary(true, byteArrayOf(1, 2, 3)))

    @Test
    fun aMessageLargerThanTheDefaultOneMebibyteLimitClosesWith1009() {
        // A message of exactly 1 MiB arrives; one byte more closes the channel.
        val nickname = "x".repeat(1_048_576 - typing("").length)
        assertEquals(1_048_576, typing(nickname).encodeToByteArray().size)
        assertServerMessageClosesWith(
            1009,
            Frame.Text(typing(nickname)),
            Frame.Text(typing(nickname + "x")),
            delivered = listOf(ChatOperation.ServerMessage.MemberTyping(ChatMember(nickname))),
        )
    }

    @Test
    fun theMessageSizeLimitIsConfigurable() =
        assertServerMessageClosesWith(
            1009,
            Frame.Text("""{"type":"member_typing","data":{"nickname":"${"x".repeat(100)}"}}"""),
            maxChannelMessageSize = 100,
        )

    @Test
    fun aFullBufferClosesWith1008AfterTheBufferedMessages() {
        val serverClose = CompletableDeferred<Deferred<CloseReason?>>()
        withServer(chat = {
            serverClose.complete(closeReason)
            repeat(5) { send(typing("member$it")) }
            for (frame in incoming) Unit
        }, channelMessageBufferSize = 2) { api, _ ->
            val channel = api.chat(ChatOperation.Request(roomId = "lobby"))
            assertEquals(1008.toShort(), serverClose.await().await()?.code)

            val received = mutableListOf<ChatOperation.ServerMessage>()
            val failure = assertFailsWith<MessageChannelClosedException> { channel.incoming.collect { received += it } }

            assertEquals(1008, failure.code)
            assertEquals(
                listOf("member0", "member1"),
                received.map { assertIs<ChatOperation.ServerMessage.MemberTyping>(it).data.nickname },
            )
        }
    }

    @Test
    fun aServerCloseCodeOtherThan1000FailsIterationWithTheCodeAndReason() =
        withServer(chat = {
            send(typing("ada"))
            close(CloseReason(4001, "kicked"))
        }) { api, _ ->
            val channel = api.chat(ChatOperation.Request(roomId = "lobby"))
            val received = mutableListOf<ChatOperation.ServerMessage>()

            val failure = assertFailsWith<MessageChannelClosedException> { channel.incoming.collect { received += it } }

            assertEquals(4001, failure.code)
            assertEquals("kicked", failure.reason)
            assertEquals(listOf<ChatOperation.ServerMessage>(ChatOperation.ServerMessage.MemberTyping(ChatMember("ada"))), received)
        }

    @Test
    fun aLostConnectionFailsIterationWith1006() {
        val opened = CompletableDeferred<Unit>()
        withServer(chat = {
            opened.complete(Unit)
            delay(60.seconds)
        }) { api, _, server ->
            val channel = api.chat(ChatOperation.Request(roomId = "lobby"))
            opened.await()
            server.stopSuspend(gracePeriodMillis = 0, timeoutMillis = 0)

            val failure = assertFailsWith<MessageChannelClosedException> { channel.incoming.toList() }

            assertEquals(1006, failure.code)
            assertNotNull(failure.cause)
        }
    }

    @Test
    fun closingTheHttpClientEndsItsChannelsAndPreventsNewOnes() {
        val disconnected = CompletableDeferred<Unit>()
        withServer(chat = {
            try {
                closeReason.await()
            } finally {
                disconnected.complete(Unit)
            }
        }) { api, _, _, httpClient ->
            val channel = api.chat(ChatOperation.Request(roomId = "lobby"))

            httpClient.close()

            assertEquals(1006, assertFailsWith<MessageChannelClosedException> { channel.incoming.toList() }.code)
            assertEquals(1006, assertFailsWith<MessageChannelClosedException> { channel.send(ChatOperation.ClientMessage.Typing) }.code)
            disconnected.await()
            assertEquals(
                1006,
                assertFailsWith<MessageChannelClosedException> { api.chat(ChatOperation.Request(roomId = "lobby")) }.code,
            )
        }
    }

    @Test
    fun aClosedHttpClientOpensNoFirstChannelEither() =
        withServer { api, _, _, httpClient ->
            httpClient.close()

            assertFailsWith<MessageChannelClosedException> { api.chat(ChatOperation.Request(roomId = "lobby")) }
        }

    @Test
    fun anIdleChannelOutlivesTheEngineReadTimeout() =
        withServer(chat = {
            // Longer than OkHttp's default 10 second read timeout, without pings.
            delay(11.seconds)
            send(typing("ada"))
        }) { api, _ ->
            val channel = api.chat(ChatOperation.Request(roomId = "lobby"))

            assertEquals(ChatOperation.ServerMessage.MemberTyping(ChatMember("ada")), channel.incoming.first())
            channel.close()
        }

    @Test
    fun aRestClientWithoutMessageChannelSupportFailsWithAClearError() =
        runBlocking {
            val httpClient = HttpClient(OkHttp)
            try {
                // A host-written client from before message channels inherits the default messageChannel.
                val client =
                    object : RestClient by KtorRestClient(httpClient, { "http://127.0.0.1" }, { "Bearer test" }) {
                        override suspend fun <C : Any, S : Any> messageChannel(
                            request: ApiRequestConvertible,
                            validStatusCodes: Set<Int>,
                            clientMessageSerializer: KSerializer<C>,
                            serverMessageSerializer: KSerializer<S>,
                        ): MessageChannel<C, S> = super.messageChannel(request, validStatusCodes, clientMessageSerializer, serverMessageSerializer)
                    }

                val error = assertFailsWith<UnsupportedOperationException> { ShowcaseWebSocketsApiService(client).chat(ChatOperation.Request(roomId = "lobby")) }

                assertEquals("message channels need a RestClient that implements messageChannel", error.message)
            } finally {
                httpClient.close()
            }
        }

    @Test
    fun channelLimitsBelowOneAreRejected() {
        val httpClient = HttpClient(OkHttp)
        try {
            val size = assertFailsWith<IllegalArgumentException> { KtorRestClient(httpClient, { "http://127.0.0.1" }, { null }, maxChannelMessageSize = 0) }
            val buffer = assertFailsWith<IllegalArgumentException> { KtorRestClient(httpClient, { "http://127.0.0.1" }, { null }, channelMessageBufferSize = 0) }

            assertEquals("maxChannelMessageSize must be at least 1 byte", size.message)
            assertEquals("channelMessageBufferSize must be at least 1 message", buffer.message)
        } finally {
            httpClient.close()
        }
    }

    /** Sends [frames] after the handshake and expects the client to deliver [delivered], then fail iteration and close with [code]. */
    private fun assertServerMessageClosesWith(
        code: Int,
        vararg frames: Frame,
        maxChannelMessageSize: Int = 1_048_576,
        delivered: List<ChatOperation.ServerMessage> = emptyList(),
    ) {
        val serverClose = CompletableDeferred<Deferred<CloseReason?>>()
        withServer(chat = {
            serverClose.complete(closeReason)
            frames.forEach { outgoing.send(it) }
            for (frame in incoming) Unit
        }, maxChannelMessageSize = maxChannelMessageSize) { api, _ ->
            val channel = api.chat(ChatOperation.Request(roomId = "lobby"))
            val received = mutableListOf<ChatOperation.ServerMessage>()

            val failure = assertFailsWith<MessageChannelClosedException> { channel.incoming.collect { received += it } }

            assertEquals(code, failure.code)
            assertEquals(delivered, received)
            assertEquals(code.toShort(), serverClose.await().await()?.code)
            assertEquals(code, assertFailsWith<MessageChannelClosedException> { channel.send(ChatOperation.ClientMessage.Typing) }.code)
        }
    }

    private fun withServer(
        chat: suspend DefaultWebSocketServerSession.() -> Unit = { showcaseChat() },
        apiKey: String? = "Bearer test",
        refusal: HttpStatusCode? = null,
        maxChannelMessageSize: Int = 1_048_576,
        channelMessageBufferSize: Int = 64,
        block: suspend (api: ShowcaseWebSocketsApiService, client: KtorRestClient) -> Unit,
    ) = withServer(chat, apiKey, refusal, maxChannelMessageSize, channelMessageBufferSize) { api, client, _, _ -> block(api, client) }

    private fun withServer(
        chat: suspend DefaultWebSocketServerSession.() -> Unit,
        block: suspend (api: ShowcaseWebSocketsApiService, client: KtorRestClient, server: EmbeddedServer<*, *>) -> Unit,
    ) = withServer(chat, "Bearer test") { api, client, server, _ -> block(api, client, server) }

    private fun withServer(
        chat: suspend DefaultWebSocketServerSession.() -> Unit = { showcaseChat() },
        apiKey: String? = "Bearer test",
        refusal: HttpStatusCode? = null,
        maxChannelMessageSize: Int = 1_048_576,
        channelMessageBufferSize: Int = 64,
        block: suspend (
            api: ShowcaseWebSocketsApiService,
            client: KtorRestClient,
            server: EmbeddedServer<*, *>,
            httpClient: HttpClient,
        ) -> Unit,
    ) = runBlocking {
        val server: EmbeddedServer<*, *> =
            embeddedServer(CIO, port = 0) {
                install(WebSockets)
                // A secured handshake is refused before the upgrade, like any other operation.
                intercept(ApplicationCallPipeline.Plugins) {
                    val status =
                        refusal ?: HttpStatusCode.Unauthorized.takeIf { call.request.headers["Authorization"] != "Bearer test" }
                    if (status != null && call.request.path().endsWith("/chat")) {
                        call.respond(status)
                        finish()
                    }
                }
                routing { webSocket("/showcase/rooms/{room_id}/chat") { chat() } }
            }.startSuspend(wait = false)
        val httpClient = HttpClient(OkHttp)
        try {
            val port = server.engine.resolvedConnectors().first().port
            val client =
                KtorRestClient(
                    httpClient = httpClient,
                    baseUrlProvider = { "http://127.0.0.1:$port" },
                    apiKeyProvider = { apiKey },
                    maxChannelMessageSize = maxChannelMessageSize,
                    channelMessageBufferSize = channelMessageBufferSize,
                )
            withTimeout(30.seconds) { block(ShowcaseWebSocketsApiService(client), client, server, httpClient) }
        } finally {
            httpClient.close()
            server.stopSuspend(gracePeriodMillis = 0, timeoutMillis = 1_000)
        }
    }

    /** The showcase chat every server implements. */
    private suspend fun DefaultWebSocketServerSession.showcaseChat() {
        val nickname = call.request.queryParameters["nickname"] ?: "anonymous"
        for (frame in incoming) {
            val message = Json.parseToJsonElement((frame as Frame.Text).readText()).jsonObject
            when (message["type"]?.jsonPrimitive?.content) {
                "say" -> {
                    val data = message["data"]!!.jsonObject
                    val requestId = data["request_id"]!!.jsonPrimitive.content
                    val text = data["text"]!!.jsonPrimitive.content
                    when {
                        text == "/close" -> {
                            send("""{"type":"room_closing"}""")
                            close(CloseReason(1000, ""))
                        }
                        text.isBlank() -> send(serverMessage("rejected") { put("request_id", requestId); put("reason", "blank text") })
                        else -> {
                            val messageId = "m-$requestId"
                            send(serverMessage("accepted") { put("request_id", requestId); put("message_id", messageId) })
                            send(
                                serverMessage("message") {
                                    put("message_id", messageId)
                                    put("author", nickname)
                                    put("text", text)
                                    put("sent_at", SENT_AT.toString())
                                },
                            )
                        }
                    }
                }
                "typing" -> send(typing(nickname))
            }
        }
    }

    private fun typing(nickname: String): String = serverMessage("member_typing") { put("nickname", nickname) }

    private fun serverMessage(
        type: String,
        data: JsonObjectBuilder.() -> Unit,
    ): String =
        buildJsonObject {
            put("type", type)
            putJsonObject("data", data)
        }.toString()

    private companion object {
        val SENT_AT = Instant.parse("2026-01-02T03:04:05Z")
    }
}
