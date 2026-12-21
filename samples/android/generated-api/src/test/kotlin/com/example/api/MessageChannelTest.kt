package com.example.api

import com.example.api.showcase.websockets.ChatOperation
import com.example.api.showcase.websockets.ShowcaseWebSocketsApiService
import com.example.api.showcase.websockets.models.ChatDraft
import com.example.api.showcase.websockets.models.ChatMember
import com.example.api.showcase.websockets.models.ChatRejection
import com.example.api.testing.ShowcaseWebSocketsApiMock
import com.example.api.testing.TestMessageChannel
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.CoroutineStart
import kotlinx.coroutines.coroutineScope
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
import okhttp3.OkHttpClient
import okhttp3.Response
import okhttp3.WebSocket
import okhttp3.WebSocketListener
import okhttp3.mockwebserver.Dispatcher
import okhttp3.mockwebserver.MockResponse
import okhttp3.mockwebserver.MockWebServer
import okhttp3.mockwebserver.RecordedRequest
import okio.ByteString.Companion.toByteString
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertTrue
import org.junit.Test
import java.util.concurrent.CopyOnWriteArrayList
import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit
import kotlin.time.Duration.Companion.seconds
import kotlin.time.Instant

/** Exercises generated message-channel clients against a real local WebSocket server. */
class MessageChannelTest {
    @Test fun sayIsAcceptedThenPostedWithTheNicknameAndTheHandshakeCarriesHeaders() =
        withServer { api, _, server ->
            val channel = api.chat(roomId = "lobby", nickname = "ada", clientVersion = "2.1")
            channel.send(ChatOperation.ClientMessage.Say(ChatDraft(requestId = "r1", text = "hello")))

            val (accepted, posted) = channel.incoming.take(2).toList()
            val receipt = (accepted as ChatOperation.ServerMessage.Accepted).data
            val message = (posted as ChatOperation.ServerMessage.Message).data
            assertEquals("r1", receipt.requestId)
            assertEquals(receipt.messageId, message.messageId)
            assertEquals("ada", message.author)
            assertEquals("hello", message.text)
            assertEquals(SENT_AT, message.sentAt)
            val handshake = server.takeRequest()
            assertEquals("/showcase/rooms/lobby/chat?nickname=ada", handshake.path)
            assertEquals("Bearer test", handshake.getHeader("Authorization"))
            assertEquals("2.1", handshake.getHeader("X-Client-Version"))
            channel.close()
        }

    @Test fun blankTextIsRejectedAndTypingIsAnnouncedAsAnonymous() =
        withServer { api, _, _ ->
            val channel = api.chat(roomId = "lobby")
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

    @Test fun aServerCloseWith1000EndsIterationNormallyAndLaterSendsThrow() =
        withServer { api, _, _ ->
            val channel = api.chat(roomId = "lobby")
            channel.send(ChatOperation.ClientMessage.Say(ChatDraft(requestId = "r1", text = "/close")))

            assertEquals(
                listOf<ChatOperation.ServerMessage>(ChatOperation.ServerMessage.RoomClosing),
                channel.incoming.toList(),
            )
            assertEquals(1000, channelEnd { channel.send(ChatOperation.ClientMessage.Typing) }.code)
        }

    @Test fun closeSends1000AndEndsIteration() {
        val chat = ShowcaseChat()
        withServer(chat = { chat }) { api, _, _ ->
            val channel = api.chat(roomId = "lobby")
            channel.close()

            assertEquals(emptyList<ChatOperation.ServerMessage>(), channel.incoming.toList())
            assertEquals(1000, chat.clientClose.await())
            assertEquals(1000, channelEnd { channel.send(ChatOperation.ClientMessage.Typing) }.code)
        }
    }

    @Test fun concurrentSendsGoOutInTheOrderTheyWereMade() {
        val received = CopyOnWriteArrayList<String>()
        val allReceived = CompletableDeferred<Unit>()
        withServer(chat = {
            object : ShowcaseChat() {
                override fun onMessage(
                    webSocket: WebSocket,
                    text: String,
                ) {
                    received +=
                        Json
                            .parseToJsonElement(
                                text,
                            ).jsonObject["data"]!!
                            .jsonObject["request_id"]!!
                            .jsonPrimitive.content
                    if (received.size == 50) allReceived.complete(Unit)
                }
            }
        }) { api, _, _ ->
            val channel = api.chat(roomId = "lobby")
            coroutineScope {
                repeat(50) { index ->
                    launch {
                        channel.send(
                            ChatOperation.ClientMessage.Say(ChatDraft(requestId = "$index", text = "hi")),
                        )
                    }
                }
            }

            allReceived.await()
            assertEquals((0 until 50).map { "$it" }, received.toList())
            channel.close()
        }
    }

    @Test fun aRefusedHandshakeThrowsTheStatusErrorAndReportsIt() {
        for (status in listOf(401, 403)) {
            withServer(refusal = status) { api, client, _ ->
                coroutineScope {
                    val reported = CompletableDeferred<ApiError>()
                    val errors =
                        launch(start = CoroutineStart.UNDISPATCHED) { client.errors.collect { reported.complete(it) } }

                    val error = assertFails<ApiError.UnexpectedStatusCode> { api.chat(roomId = "lobby") }

                    assertEquals(status, error.statusCode)
                    assertEquals(status, error.response?.statusCode)
                    assertEquals(error, reported.await())
                    errors.cancel()
                }
            }
        }
    }

    @Test fun aMissingApiKeyThrowsBeforeConnecting() =
        withServer(apiKey = null) { api, _, server ->
            assertFails<ApiError.ApiKeyRequired> { api.chat(roomId = "lobby") }
            assertEquals(0, server.requestCount)
        }

    @Test fun undeclaredMessageTypesAreSkipped() =
        withServer(chat = {
            onOpen { webSocket ->
                webSocket.send("""{"type":"added_later","data":{"anything":true}}""")
                webSocket.send("""{"type":"room_closing"}""")
                webSocket.close(1000, null)
            }
        }) { api, _, _ ->
            val channel = api.chat(roomId = "lobby")

            assertEquals(
                listOf<ChatOperation.ServerMessage>(ChatOperation.ServerMessage.RoomClosing),
                channel.incoming.toList(),
            )
        }

    @Test fun undecodableDeclaredDataFailsIterationAndClosesWith1007() =
        assertServerMessageClosesWith(1007, { it.send("""{"type":"accepted","data":{"request_id":"r1"}}""") })

    @Test fun aMessageThatIsNotAnObjectWithAStringTypeClosesWith1007() {
        assertServerMessageClosesWith(1007, { it.send("""["accepted"]""") })
        assertServerMessageClosesWith(1007, { it.send("""{"type":7}""") })
        assertServerMessageClosesWith(1007, { it.send("not json") })
    }

    @Test fun aBinaryMessageFailsIterationAndClosesWith1003() =
        assertServerMessageClosesWith(1003, { it.send(byteArrayOf(1, 2, 3).toByteString()) })

    @Test fun aMessageLargerThanTheDefaultOneMebibyteLimitClosesWith1009() {
        // A message of exactly 1 MiB arrives; one byte more closes the channel.
        val nickname = "x".repeat(1_048_576 - typing("").length)
        assertEquals(1_048_576, typing(nickname).encodeToByteArray().size)
        assertServerMessageClosesWith(
            1009,
            {
                it.send(typing(nickname))
                it.send(typing(nickname + "x"))
            },
            delivered = listOf(ChatOperation.ServerMessage.MemberTyping(ChatMember(nickname))),
        )
    }

    @Test fun theMessageSizeLimitIsConfigurable() =
        assertServerMessageClosesWith(
            1009,
            { it.send(typing("x".repeat(100))) },
            maxChannelMessageSize = 100,
        )

    @Test fun aFullBufferClosesWith1008AfterTheBufferedMessages() {
        val chat = ShowcaseChat(open = { webSocket -> repeat(5) { webSocket.send(typing("member$it")) } })
        withServer(chat = { chat }, channelMessageBufferSize = 2) { api, _, _ ->
            val channel = api.chat(roomId = "lobby")
            assertEquals(1008, chat.clientClose.await())

            val received = mutableListOf<ChatOperation.ServerMessage>()
            val failure = channelEnd { channel.incoming.collect { received += it } }

            assertEquals(1008, failure.code)
            assertEquals(
                listOf("member0", "member1"),
                received.map {
                    (it as ChatOperation.ServerMessage.MemberTyping).data.nickname
                },
            )
        }
    }

    @Test fun aServerCloseCodeOtherThan1000FailsIterationWithTheCodeAndReason() =
        withServer(chat = {
            onOpen { webSocket ->
                webSocket.send(typing("ada"))
                webSocket.close(4001, "kicked")
            }
        }) { api, _, _ ->
            val channel = api.chat(roomId = "lobby")
            val received = mutableListOf<ChatOperation.ServerMessage>()

            val failure = channelEnd { channel.incoming.collect { received += it } }

            assertEquals(4001, failure.code)
            assertEquals("kicked", failure.reason)
            assertEquals(
                listOf<ChatOperation.ServerMessage>(ChatOperation.ServerMessage.MemberTyping(ChatMember("ada"))),
                received,
            )
        }

    @Test fun aLostConnectionFailsIterationWith1006() =
        withServer(chat = { onOpen { webSocket -> webSocket.cancel() } }) { api, _, _ ->
            val channel = api.chat(roomId = "lobby")

            val failure = channelEnd { channel.incoming.toList() }

            assertEquals(1006, failure.code)
            assertNotNull(failure.cause)
        }

    @Test fun anIdleChannelOutlivesTheReadTimeout() =
        withServer(
            chat = {
                onOpen { webSocket ->
                    // Three times the client's read timeout, without pings.
                    Thread.sleep(3_000)
                    webSocket.send(typing("ada"))
                }
            },
            httpClient = OkHttpClient.Builder().readTimeout(1, TimeUnit.SECONDS).build(),
        ) { api, _, _ ->
            val channel = api.chat(roomId = "lobby")

            assertEquals(ChatOperation.ServerMessage.MemberTyping(ChatMember("ada")), channel.incoming.first())
            channel.close()
        }

    @Test fun aSendOkHttpCannotQueueThrowsAndClosesTheChannelWith1001() {
        // The server stops reading at the first message, so OkHttp's 16 MiB outgoing queue fills up.
        val release = CountDownLatch(1)
        val received = CopyOnWriteArrayList<String>()
        val chat =
            object : ShowcaseChat() {
                override fun onMessage(
                    webSocket: WebSocket,
                    text: String,
                ) {
                    release.await(30, TimeUnit.SECONDS)
                    received +=
                        Json
                            .parseToJsonElement(
                                text,
                            ).jsonObject["data"]!!
                            .jsonObject["request_id"]!!
                            .jsonPrimitive.content
                }
            }
        withServer(chat = { chat }) { api, _, _ ->
            val channel = api.chat(roomId = "lobby")
            val text = "x".repeat(1_048_576)
            var sent = 0

            val failure =
                channelEnd {
                    while (sent < 64) {
                        channel.send(ChatOperation.ClientMessage.Say(ChatDraft(requestId = "$sent", text = text)))
                        sent++
                    }
                }

            release.countDown()
            assertEquals(1001, failure.code)
            assertTrue("Only $sent messages fit before the queue limit", sent in 1 until 64)
            assertEquals(1001, channelEnd { channel.incoming.toList() }.code)
            // Every send that returned went out before OkHttp's close: none was dropped.
            assertEquals(1001, chat.clientClose.await())
            assertEquals((0 until sent).map { "$it" }, received.toList())
        }
    }

    @Test fun mocksHandOutTestMessageChannels() =
        runBlocking {
            val mock = ShowcaseWebSocketsApiMock()
            val channel = TestMessageChannel<ChatOperation.ClientMessage, ChatOperation.ServerMessage>()
            mock.chatHandler = { channel }

            val opened = mock.chat(roomId = "lobby", nickname = "ada")
            opened.send(ChatOperation.ClientMessage.Typing)
            channel.emit(ChatOperation.ServerMessage.RoomClosing)
            channel.close(4001, "kicked")

            assertEquals(listOf(ChatOperation.Request(roomId = "lobby", nickname = "ada")), mock.chatCalls)
            assertEquals(listOf<ChatOperation.ClientMessage>(ChatOperation.ClientMessage.Typing), channel.sent)
            val received = mutableListOf<ChatOperation.ServerMessage>()
            val failure = channelEnd { opened.incoming.collect { received += it } }
            assertEquals(listOf<ChatOperation.ServerMessage>(ChatOperation.ServerMessage.RoomClosing), received)
            assertEquals(4001, failure.code)
            assertEquals("kicked", failure.reason)
            assertEquals(4001, channelEnd { opened.send(ChatOperation.ClientMessage.Typing) }.code)
        }

    @Test fun aTestMessageChannelClosedWith1000EndsIterationNormally() =
        runBlocking {
            val channel = TestMessageChannel<ChatOperation.ClientMessage, ChatOperation.ServerMessage>()
            channel.emit(ChatOperation.ServerMessage.RoomClosing)
            channel.close()

            assertEquals(
                listOf<ChatOperation.ServerMessage>(ChatOperation.ServerMessage.RoomClosing),
                channel.incoming.toList(),
            )
        }

    @Test fun aRestClientWithoutMessageChannelSupportFailsWithAClearError() =
        runBlocking {
            // A host-written client from before message channels inherits the default messageChannel.
            val base = createRestClient(OkHttpClient(), { "http://127.0.0.1" }, { "Bearer test" })
            val client =
                object : RestClient by base {
                    override suspend fun <C : Any, S : Any> messageChannel(
                        request: ApiRequestConvertible,
                        validStatusCodes: Set<Int>,
                        clientMessageSerializer: KSerializer<C>,
                        serverMessageSerializer: KSerializer<S>,
                    ): MessageChannel<C, S> =
                        super.messageChannel(
                            request,
                            validStatusCodes,
                            clientMessageSerializer,
                            serverMessageSerializer,
                        )
                }

            val error =
                assertFails<UnsupportedOperationException> {
                    ShowcaseWebSocketsApiService(
                        client,
                    ).chat(roomId = "lobby")
                }

            assertEquals("message channels need a RestClient that implements messageChannel", error.message)
        }

    @Test fun channelLimitsBelowOneAreRejected() {
        val size =
            assertFails<IllegalArgumentException> {
                RetrofitRestClient(OkHttpClient(), { "http://127.0.0.1" }, maxChannelMessageSize = 0)
            }
        val buffer =
            assertFails<IllegalArgumentException> {
                RetrofitRestClient(OkHttpClient(), { "http://127.0.0.1" }, channelMessageBufferSize = 0)
            }

        assertEquals("maxChannelMessageSize must be at least 1 byte", size.message)
        assertEquals("channelMessageBufferSize must be at least 1 message", buffer.message)
    }

    /**
     * Lets the server send messages once the handshake succeeds and expects the client to deliver [delivered],
     * then fail iteration and close with [code].
     */
    private fun assertServerMessageClosesWith(
        code: Int,
        send: (WebSocket) -> Unit,
        maxChannelMessageSize: Int = 1_048_576,
        delivered: List<ChatOperation.ServerMessage> = emptyList(),
    ) {
        val chat = ShowcaseChat(open = send)
        withServer(chat = { chat }, maxChannelMessageSize = maxChannelMessageSize) { api, _, _ ->
            val channel = api.chat(roomId = "lobby")
            val received = mutableListOf<ChatOperation.ServerMessage>()

            assertEquals(code, channelEnd { channel.incoming.collect { received += it } }.code)
            assertEquals(delivered, received)
            assertEquals(code, chat.clientClose.await())
            assertEquals(code, channelEnd { channel.send(ChatOperation.ClientMessage.Typing) }.code)
        }
    }

    private fun withServer(
        chat: (RecordedRequest) -> WebSocketListener = {
            ShowcaseChat(
                nickname =
                    it.requestUrl?.queryParameter("nickname") ?: "anonymous",
            )
        },
        apiKey: String? = "Bearer test",
        refusal: Int? = null,
        maxChannelMessageSize: Int = 1_048_576,
        channelMessageBufferSize: Int = 64,
        httpClient: OkHttpClient = OkHttpClient(),
        block: suspend (api: ShowcaseWebSocketsApiService, client: RestClient, server: MockWebServer) -> Unit,
    ) = runBlocking {
        val server = MockWebServer()
        server.dispatcher =
            object : Dispatcher() {
                override fun dispatch(request: RecordedRequest): MockResponse {
                    // A secured handshake is refused before the upgrade, like any other operation.
                    val status = refusal ?: 401.takeIf { request.getHeader("Authorization") != "Bearer test" }
                    return if (status !=
                        null
                    ) {
                        MockResponse().setResponseCode(status)
                    } else {
                        MockResponse().withWebSocketUpgrade(chat(request))
                    }
                }
            }
        server.start()
        try {
            val client =
                createRestClient(
                    httpClient = httpClient,
                    baseUrlProvider = { server.url("/").toString() },
                    apiKeyProvider = { apiKey },
                    maxChannelMessageSize = maxChannelMessageSize,
                    channelMessageBufferSize = channelMessageBufferSize,
                )
            withTimeout(30.seconds) { block(ShowcaseWebSocketsApiService(client), client, server) }
        } finally {
            server.shutdown()
            httpClient.dispatcher.executorService.shutdown()
            httpClient.connectionPool.evictAll()
        }
    }

    /** A server listener that only acts once the handshake succeeds. */
    private fun onOpen(open: (WebSocket) -> Unit) = ShowcaseChat(open = open)

    /**
     * The showcase chat every server implements. [open] runs once the handshake succeeds, and [clientClose]
     * completes with the code the client closes with.
     */
    private open class ShowcaseChat(
        private val nickname: String = "anonymous",
        private val open: (WebSocket) -> Unit = {},
    ) : WebSocketListener() {
        val clientClose = CompletableDeferred<Int>()

        override fun onOpen(
            webSocket: WebSocket,
            response: Response,
        ) {
            open(webSocket)
        }

        override fun onMessage(
            webSocket: WebSocket,
            text: String,
        ) {
            val message = Json.parseToJsonElement(text).jsonObject
            when (message["type"]?.jsonPrimitive?.content) {
                "say" -> {
                    val data = message["data"]!!.jsonObject
                    val requestId = data["request_id"]!!.jsonPrimitive.content
                    val text = data["text"]!!.jsonPrimitive.content
                    when {
                        text == "/close" -> {
                            webSocket.send("""{"type":"room_closing"}""")
                            webSocket.close(1000, null)
                        }

                        text.isBlank() -> {
                            webSocket.send(
                                serverMessage("rejected") {
                                    put("request_id", requestId)
                                    put("reason", "blank text")
                                },
                            )
                        }

                        else -> {
                            val messageId = "m-$requestId"
                            webSocket.send(
                                serverMessage("accepted") {
                                    put("request_id", requestId)
                                    put("message_id", messageId)
                                },
                            )
                            webSocket.send(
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

                "typing" -> {
                    webSocket.send(typing(nickname))
                }
            }
        }

        override fun onClosing(
            webSocket: WebSocket,
            code: Int,
            reason: String,
        ) {
            clientClose.complete(code)
            webSocket.close(1000, null)
        }
    }

    private companion object {
        val SENT_AT: Instant = Instant.parse("2026-01-02T03:04:05Z")

        fun typing(nickname: String): String = serverMessage("member_typing") { put("nickname", nickname) }

        fun serverMessage(
            type: String,
            data: JsonObjectBuilder.() -> Unit,
        ): String =
            buildJsonObject {
                put("type", type)
                putJsonObject("data", data)
            }.toString()

        /** The [MessageChannelClosedException] a channel ended with, which reaches callers as an [ApiError.Transport]. */
        suspend fun channelEnd(block: suspend () -> Unit): MessageChannelClosedException {
            val failure = assertFails<ApiError.Transport> { block() }
            return failure.cause as? MessageChannelClosedException
                ?: throw AssertionError("Unexpected cause: ${failure.cause}", failure)
        }

        inline fun <reified T : Throwable> assertFails(block: () -> Unit): T {
            try {
                block()
            } catch (failure: Throwable) {
                if (failure is T) return failure
                throw AssertionError("Expected ${T::class.simpleName} but caught $failure", failure)
            }
            throw AssertionError("Expected ${T::class.simpleName} but nothing was thrown")
        }
    }
}
