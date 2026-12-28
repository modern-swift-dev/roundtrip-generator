package com.example.api

import com.example.api.showcase.websockets.ShowcaseWebSocketsChatClientMessage
import com.example.api.showcase.websockets.ShowcaseWebSocketsChatRequest
import com.example.api.showcase.websockets.ShowcaseWebSocketsChatServerMessage
import com.example.api.showcase.websockets.ShowcaseWebSocketsController
import com.example.api.showcase.websockets.ShowcaseWebSocketsService
import com.example.api.showcase.websockets.models.ChatMember
import com.example.api.showcase.websockets.models.ChatMessage
import com.example.api.showcase.websockets.models.ChatReceipt
import com.example.api.showcase.websockets.models.ChatRejection
import jakarta.servlet.Filter
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.awaitCancellation
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.flow.flow
import kotlinx.coroutines.flow.transformWhile
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.withTimeout
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertNull
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.assertThrows
import org.springframework.beans.factory.ObjectProvider
import org.springframework.beans.factory.annotation.Value
import org.springframework.boot.SpringBootConfiguration
import org.springframework.boot.autoconfigure.EnableAutoConfiguration
import org.springframework.boot.builder.SpringApplicationBuilder
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Configuration
import org.springframework.context.annotation.Import
import org.springframework.http.HttpStatus
import org.springframework.mock.web.MockHttpServletRequest
import org.springframework.web.server.ResponseStatusException
import java.io.DataInputStream
import java.net.Socket
import java.net.URI
import java.net.http.HttpClient
import java.net.http.HttpRequest
import java.net.http.HttpResponse
import java.net.http.WebSocket
import java.net.http.WebSocketHandshakeException
import java.nio.ByteBuffer
import java.time.Duration
import java.util.Base64
import java.util.UUID
import java.util.concurrent.CompletableFuture
import java.util.concurrent.CompletionStage
import java.util.concurrent.ExecutionException
import java.util.concurrent.LinkedBlockingQueue
import java.util.concurrent.TimeUnit
import kotlin.concurrent.thread
import kotlin.time.Instant

@SpringBootTest(
    classes = [MessageChannelHttpTest.App::class],
    webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT,
    properties = [
        "generated.message-channels.ping-interval=300ms",
        "generated.message-channels.max-message-size=1KB",
        "generated.message-channels.incoming-buffer-size=4",
    ],
)
class MessageChannelHttpTest {
    @Value("\${local.server.port}")
    var port: Int = 0

    @SpringBootConfiguration
    @EnableAutoConfiguration
    @Import(ShowcaseWebSocketsController::class, GeneratedMessageChannels::class, GeneratedSerializationConfiguration::class)
    class App {
        @Bean
        fun security(): GeneratedSecurityMiddleware =
            object : GeneratedSecurityMiddleware {
                override suspend fun requireAuthorization(request: GeneratedSecurityRequest) {
                    if (request.request.getHeader("Authorization") != "Bearer good") {
                        throw ResponseStatusException(HttpStatus.UNAUTHORIZED)
                    }
                }

                override suspend fun authorizeOptional(request: GeneratedSecurityRequest) = Unit
            }

        @Bean
        fun service(): ShowcaseWebSocketsService = ChatService
    }

    /** The showcase chat, served the same way by every sample server, plus rooms that exercise failures. */
    object ChatService : ShowcaseWebSocketsService {
        @Volatile
        var lastRequest: ShowcaseWebSocketsChatRequest? = null

        @Volatile
        var cancelled = CompletableDeferred<Unit>()

        override suspend fun chat(
            request: ShowcaseWebSocketsChatRequest,
            incoming: Flow<ShowcaseWebSocketsChatClientMessage>,
        ): Flow<ShowcaseWebSocketsChatServerMessage> {
            lastRequest = request
            return when (request.roomId) {
                "missing" -> throw ResponseStatusException(HttpStatus.NOT_FOUND)
                "broken" -> error("room is broken")
                "failing" -> flow { error("room failed") }
                "timeout" -> flow { withTimeout(50) { awaitCancellation() } }
                "stalled" -> flow { awaitCancellation() }
                "greeting" ->
                    flow {
                        incoming.first()
                        emit(ShowcaseWebSocketsChatServerMessage.MemberTyping(ChatMember("greeter")))
                        awaitCancellation()
                    }
                else -> chat(request.nickname ?: "anonymous", incoming, watched = request.roomId == "watched")
            }
        }

        private fun chat(
            nickname: String,
            incoming: Flow<ShowcaseWebSocketsChatClientMessage>,
            watched: Boolean,
        ): Flow<ShowcaseWebSocketsChatServerMessage> =
            flow {
                try {
                    incoming
                        .transformWhile { message ->
                            when (message) {
                                is ShowcaseWebSocketsChatClientMessage.Say if message.data.text == "/close" -> {
                                    emit(ShowcaseWebSocketsChatServerMessage.RoomClosing)
                                }

                                is ShowcaseWebSocketsChatClientMessage.Say if message.data.text.isBlank() -> {
                                    emit(ShowcaseWebSocketsChatServerMessage.Rejected(ChatRejection(message.data.requestId, "Text is blank")))
                                }

                                is ShowcaseWebSocketsChatClientMessage.Say -> {
                                    val messageId = UUID.randomUUID().toString()
                                    emit(ShowcaseWebSocketsChatServerMessage.Accepted(ChatReceipt(message.data.requestId, messageId)))
                                    emit(
                                        ShowcaseWebSocketsChatServerMessage.Message(
                                            ChatMessage(messageId, nickname, message.data.text, Instant.parse("2026-01-02T03:04:05Z")),
                                        ),
                                    )
                                }

                                ShowcaseWebSocketsChatClientMessage.Typing -> {
                                    emit(ShowcaseWebSocketsChatServerMessage.MemberTyping(ChatMember(nickname)))
                                }
                            }
                            !(message is ShowcaseWebSocketsChatClientMessage.Say && message.data.text == "/close")
                        }.collect { emit(it) }
                } finally {
                    if (watched) cancelled.complete(Unit)
                }
            }
    }

    class Recorder : WebSocket.Listener {
        private val events = LinkedBlockingQueue<String>()
        private val text = StringBuilder()

        override fun onOpen(webSocket: WebSocket) {
            webSocket.request(Long.MAX_VALUE)
        }

        override fun onText(
            webSocket: WebSocket,
            data: CharSequence,
            last: Boolean,
        ): CompletionStage<*>? {
            text.append(data)
            if (last) {
                events.add(text.toString())
                text.setLength(0)
            }
            return null
        }

        override fun onClose(
            webSocket: WebSocket,
            statusCode: Int,
            reason: String,
        ): CompletionStage<*>? {
            events.add("close $statusCode")
            return null
        }

        override fun onError(
            webSocket: WebSocket,
            error: Throwable,
        ) {
            events.add("error $error")
        }

        fun next(): String = events.poll(STUCK_AFTER_SECONDS, TimeUnit.SECONDS) ?: "nothing within $STUCK_AFTER_SECONDS s"

        fun nextWithin(millis: Long): String? = events.poll(millis, TimeUnit.MILLISECONDS)
    }

    private val good = "roundtrip.header.${encode("Authorization")}.${encode("Bearer good")}"

    private fun encode(value: String) = Base64.getUrlEncoder().withoutPadding().encodeToString(value.toByteArray())

    private fun connect(
        room: String = "lobby",
        query: String = "",
        subprotocols: List<String> = listOf("roundtrip", good),
        headers: Map<String, String> = emptyMap(),
        recorder: Recorder = Recorder(),
    ): WebSocket {
        val builder = HttpClient.newHttpClient().newWebSocketBuilder()
        headers.forEach { (name, value) -> builder.header(name, value) }
        if (subprotocols.isNotEmpty()) {
            builder.subprotocols(subprotocols.first(), *subprotocols.drop(1).toTypedArray())
        }
        return builder.buildAsync(URI("ws://localhost:$port/showcase/rooms/$room/chat$query"), recorder).get(STUCK_AFTER_SECONDS, TimeUnit.SECONDS)
    }

    private fun handshakeStatus(
        room: String,
        headers: Map<String, String> = emptyMap(),
        subprotocols: List<String> = listOf("roundtrip", good),
    ): Int? {
        val failure = runCatching { connect(room, headers = headers, subprotocols = subprotocols) }.exceptionOrNull()
        return generateSequence(failure) { it.cause }
            .filterIsInstance<WebSocketHandshakeException>()
            .firstOrNull()
            ?.response
            ?.statusCode()
    }

    @Test
    fun exchangesClientAndServerMessagesAsTypedJsonTextFrames() {
        val recorder = Recorder()
        val channel = connect(query = "?nickname=ann", recorder = recorder)

        channel.sendText("""{"type":"say","data":{"request_id":"r1","text":"hello"}}""", true).get()
        val accepted = recorder.next()
        val messageId = Regex(""""message_id":"([^"]+)"""").find(accepted)!!.groupValues[1]
        assertEquals("""{"type":"accepted","data":{"request_id":"r1","message_id":"$messageId"}}""", accepted)
        assertEquals(
            """{"type":"message","data":{"message_id":"$messageId","author":"ann","text":"hello","sent_at":"2026-01-02T03:04:05Z"}}""",
            recorder.next(),
        )

        channel.sendText("""{"type":"say","data":{"request_id":"r2","text":"  "}}""", true).get()
        assertEquals("""{"type":"rejected","data":{"request_id":"r2","reason":"Text is blank"}}""", recorder.next())

        channel.sendText("""{"type":"typing"}""", true).get()
        assertEquals("""{"type":"member_typing","data":{"nickname":"ann"}}""", recorder.next())

        channel.sendText("""{"type":"say","data":{"request_id":"r3","text":"/close"}}""", true).get()
        assertEquals("""{"type":"room_closing"}""", recorder.next())
        assertEquals("close 1000", recorder.next())
    }

    @Test
    fun authorsWithoutANicknameAreAnonymous() {
        val recorder = Recorder()
        val channel = connect(recorder = recorder)

        channel.sendText("""{"type":"typing"}""", true).get()

        assertEquals("""{"type":"member_typing","data":{"nickname":"anonymous"}}""", recorder.next())
    }

    @Test
    fun skipsClientMessagesOfUndeclaredTypes() {
        val recorder = Recorder()
        val channel = connect(recorder = recorder)

        channel.sendText("""{"type":"wave","data":{"hand":"left"}}""", true).get()
        channel.sendText("""{"type":"typing"}""", true).get()

        assertEquals("""{"type":"member_typing","data":{"nickname":"anonymous"}}""", recorder.next())
    }

    @Test
    fun readsHeadersFromSubprotocolEntriesAndSelectsRoundtrip() {
        val version = "roundtrip.header.${encode("X-Client-Version")}.${encode("2.1.0")}"

        val channel = connect(subprotocols = listOf("roundtrip", good, version))

        assertEquals("roundtrip", channel.subprotocol)
        assertEquals("2.1.0", ChatService.lastRequest?.clientVersion)
        assertEquals("Bearer good", ChatService.lastRequest?.apiKey)
    }

    @Test
    fun subprotocolEntriesCannotForgeHeadersThatBrowsersAndProxiesSet() {
        val reserved = listOf("Cookie", "Origin", "Forwarded", "X-Forwarded-For", "x-real-ip", "Sec-Fetch-Site", "Proxy-Authorization")
        val entries = (reserved + "X-Tenant-Id").joinToString { "roundtrip.header.${encode(it)}.${encode("forged")}" }
        val request = GeneratedHandshakeRequest(MockHttpServletRequest().apply { addHeader("Sec-WebSocket-Protocol", entries) })

        reserved.forEach { assertNull(request.getHeader(it), it) }
        assertEquals("forged", request.getHeader("X-Tenant-Id"))
        assertEquals(listOf("Sec-WebSocket-Protocol", "X-Tenant-Id"), request.headerNames.toList())
    }

    @Test
    fun acceptsRealHeadersAndClientsOfferingNoSubprotocol() {
        val channel =
            connect(subprotocols = emptyList(), headers = mapOf("Authorization" to "Bearer good", "X-Client-Version" to "3.0.0"))

        assertEquals("", channel.subprotocol)
        assertEquals("3.0.0", ChatService.lastRequest?.clientVersion)
    }

    @Test
    fun aHeaderTheRequestCarriesWinsOverItsSubprotocolEntry() {
        assertEquals(401, handshakeStatus("lobby", headers = mapOf("Authorization" to "Bearer bad")))
    }

    @Test
    fun aPlainGetAnswers426WithoutRunningSecurityOrTheService() {
        ChatService.lastRequest = null
        val response =
            HttpClient.newHttpClient().send(
                HttpRequest.newBuilder(URI("http://localhost:$port/showcase/rooms/plain/chat")).header("Authorization", "Bearer bad").build(),
                HttpResponse.BodyHandlers.discarding(),
            )

        assertEquals(426, response.statusCode())
        assertEquals("websocket", response.headers().firstValue("Upgrade").orElse(null))
        assertEquals(null, ChatService.lastRequest)
    }

    @Test
    fun errorsBeforeTheUpgradeKeepTheirHttpResponses() {
        assertEquals(401, handshakeStatus("lobby", subprotocols = listOf("roundtrip")))
        assertEquals(404, handshakeStatus("missing"))
        assertEquals(500, handshakeStatus("broken"))
    }

    @Test
    fun malformedFramesAndUndecodableDataCloseWith1007() {
        for (frame in listOf("not json", "[1]", """{"type":7}""", """{"type":"say"}""", """{"type":"say","data":{"text":"hi"}}""")) {
            val recorder = Recorder()
            val channel = connect(recorder = recorder)

            channel.sendText(frame, true).get()

            assertEquals("close 1007", recorder.next(), frame)
        }
    }

    @Test
    fun binaryFramesCloseWith1003() {
        val recorder = Recorder()
        val channel = connect(recorder = recorder)

        channel.sendBinary(ByteBuffer.wrap(byteArrayOf(1, 2, 3)), true).get()

        assertEquals("close 1003", recorder.next())
    }

    @Test
    fun anErrorThrownByTheServerFlowClosesWith1011() {
        val recorder = Recorder()
        connect("failing", recorder = recorder)

        assertEquals("close 1011", recorder.next())
    }

    @Test
    fun aTimeoutInTheServerFlowClosesWith1011() {
        val recorder = Recorder()
        connect("timeout", recorder = recorder)

        assertEquals("close 1011", recorder.next())
    }

    @Test
    fun messagesLargerThanTheLimitInUtf8BytesCloseWith1009() {
        val recorder = Recorder()
        val channel = connect(recorder = recorder)

        channel.sendText("""{"type":"say","data":{"request_id":"r1","text":"${"é".repeat(450)}"}}""", true).get()
        assertTrue(recorder.next().startsWith("""{"type":"accepted""""))
        recorder.next()

        channel.sendText("""{"type":"say","data":{"request_id":"r2","text":"${"é".repeat(520)}"}}""", true).get()
        assertEquals("close 1009", recorder.next())
    }

    @Test
    fun overflowingTheIncomingBufferClosesWith1008() {
        val recorder = Recorder()
        val channel = connect("stalled", recorder = recorder)

        repeat(5) { channel.sendText("""{"type":"typing"}""", true).get() }

        assertEquals("close 1008", recorder.next())
    }

    @Test
    fun clientsThatAnswerPingsStayConnected() {
        val recorder = Recorder()
        connect(recorder = recorder)

        assertEquals(null, recorder.nextWithin(1_200))
    }

    @Test
    fun pingsAndTerminatesAConnectionThatDoesNotAnswerThePreviousPing() {
        ChatService.cancelled = CompletableDeferred()
        Socket("localhost", port).use { socket ->
            socket.soTimeout = STUCK_AFTER_SECONDS.toInt() * 1_000
            socket.getOutputStream().write(
                (
                    "GET /showcase/rooms/watched/chat HTTP/1.1\r\nHost: localhost\r\nUpgrade: websocket\r\nConnection: Upgrade\r\n" +
                        "Sec-WebSocket-Key: dGhlIHNhbXBsZSBub25jZQ==\r\nSec-WebSocket-Version: 13\r\nAuthorization: Bearer good\r\n\r\n"
                ).toByteArray(),
            )
            val input = DataInputStream(socket.getInputStream())
            val statusLine = input.readHttpLine()
            assertTrue(statusLine.startsWith("HTTP/1.1 101"), statusLine)
            while (input.readHttpLine().isNotEmpty()) {
                // Skip the handshake response headers.
            }

            val opcodes = mutableListOf<Int>()
            var closeCode: Int? = null
            while (closeCode == null) {
                val opcode = input.readUnsignedByte() and 0x0F
                val length = input.readUnsignedByte() and 0x7F
                val payload = ByteArray(length).also(input::readFully)
                opcodes += opcode
                if (opcode == 0x8) {
                    closeCode = ((payload[0].toInt() and 0xFF) shl 8) or (payload[1].toInt() and 0xFF)
                }
            }

            assertEquals(listOf(0x9, 0x8), opcodes)
            assertEquals(1001, closeCode)
        }
        runBlocking { withTimeout(STUCK_AFTER_SECONDS * 1_000) { ChatService.cancelled.await() } }
    }

    @Test
    fun aServiceMayStopReadingWithoutEndingTheChannel() {
        val recorder = Recorder()
        val channel = connect("greeting", recorder = recorder)

        channel.sendText("""{"type":"typing"}""", true).get()
        assertEquals("""{"type":"member_typing","data":{"nickname":"greeter"}}""", recorder.next())
        // More messages than the buffer of 4 holds.
        repeat(10) { channel.sendText("""{"type":"typing"}""", true).get() }

        assertEquals(null, recorder.nextWithin(500))
        channel.sendText("not json", true).get()
        assertEquals("close 1007", recorder.next())
    }

    @Test
    fun clientDisconnectCancelsTheServerFlow() {
        ChatService.cancelled = CompletableDeferred()
        val channel = connect("watched")

        channel.abort()

        runBlocking { withTimeout(STUCK_AFTER_SECONDS * 1_000) { ChatService.cancelled.await() } }
    }

    @Test
    fun stoppingTheApplicationClosesOpenChannelsWith1001() {
        val context =
            SpringApplicationBuilder(App::class.java)
                .properties("server.port=0", "server.shutdown=graceful", "spring.lifecycle.timeout-per-shutdown-phase=2m")
                .run()
        val port = context.environment.getProperty("local.server.port")
        val recorder = Recorder()
        HttpClient
            .newHttpClient()
            .newWebSocketBuilder()
            .subprotocols("roundtrip", good)
            .buildAsync(URI("ws://localhost:$port/showcase/rooms/lobby/chat"), recorder)
            .get(STUCK_AFTER_SECONDS, TimeUnit.SECONDS)

        val start = System.nanoTime()
        context.close()

        assertEquals("close 1001", recorder.next())
        assertTrue((System.nanoTime() - start) / 1_000_000_000 < STUCK_AFTER_SECONDS, "shutdown waited for the open channel")
    }

    /** Clients see their channel open before the server has started to serve it, or after the application began to stop. */
    @Test
    fun channelsThatOpenWhileTheApplicationStopsCloseWith1001() {
        val context = SpringApplicationBuilder(App::class.java).properties("server.port=0").run()
        val client = HttpClient.newHttpClient()
        val uri = URI("ws://localhost:${context.environment.getProperty("local.server.port")}/showcase/rooms/lobby/chat")

        fun open(): Pair<Recorder, CompletableFuture<WebSocket>> {
            val recorder = Recorder()
            return recorder to client.newWebSocketBuilder().subprotocols("roundtrip", good).buildAsync(uri, recorder)
        }

        val channels = context.getBean(GeneratedMessageChannels::class.java)
        repeat(300) {
            val (recorder, socket) = open()
            socket.get(STUCK_AFTER_SECONDS, TimeUnit.SECONDS)
            channels.stop()
            assertEquals("close 1001", recorder.next())

            val refusal = assertThrows<ExecutionException> { open().second.get(STUCK_AFTER_SECONDS, TimeUnit.SECONDS) }.cause
            assertEquals(503, (refusal as WebSocketHandshakeException).response.statusCode())
            channels.start()
        }

        val opening = List(100) { open() }
        opening[20].second.get(STUCK_AFTER_SECONDS, TimeUnit.SECONDS)
        context.close()

        val opened = opening.filter { (_, socket) -> runCatching { socket.get(STUCK_AFTER_SECONDS, TimeUnit.SECONDS) }.isSuccess }
        assertEquals(List(opened.size) { "close 1001" }, opened.map { (recorder, _) -> recorder.next() })
    }

    /** Stops the channels after a handshake is accepted and before its channel opens. */
    @Configuration
    class StopBeforeOpening {
        val stopReturnedEarly = CompletableFuture<Boolean>()

        @Bean
        fun stopBeforeOpeningFilter(channels: ObjectProvider<GeneratedMessageChannels>) =
            Filter { request, response, chain ->
                chain.doFilter(request, response)
                val stop = thread { channels.getObject().stop() }
                stopReturnedEarly.complete(stop.join(Duration.ofMillis(500)))
            }
    }

    @Test
    fun stoppingWaitsForAChannelWhoseHandshakeIsAccepted() {
        SpringApplicationBuilder(App::class.java, StopBeforeOpening::class.java).properties("server.port=0").run().use { context ->
            val recorder = Recorder()
            HttpClient
                .newHttpClient()
                .newWebSocketBuilder()
                .subprotocols("roundtrip", good)
                .buildAsync(URI("ws://localhost:${context.environment.getProperty("local.server.port")}/showcase/rooms/lobby/chat"), recorder)
                .get(STUCK_AFTER_SECONDS, TimeUnit.SECONDS)
            assertEquals("close 1001", recorder.next())
            assertEquals(false, context.getBean(StopBeforeOpening::class.java).stopReturnedEarly.get(STUCK_AFTER_SECONDS, TimeUnit.SECONDS))
        }
    }

    private fun DataInputStream.readHttpLine(): String =
        buildString {
            while (true) {
                val char = readUnsignedByte().toChar()
                if (char == '\n') break
                if (char != '\r') append(char)
            }
        }
}

@SpringBootTest(classes = [MessageChannelHttpTest.App::class], webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
class MessageChannelDefaultsHttpTest {
    @Value("\${local.server.port}")
    var port: Int = 0

    @Test
    fun acceptsMessagesUpTo1MiBThatSpanSeveralContainerBuffers() {
        val recorder = MessageChannelHttpTest.Recorder()
        val auth = "roundtrip.header.${Base64.getUrlEncoder().withoutPadding().encodeToString("Authorization".toByteArray())}." +
            Base64.getUrlEncoder().withoutPadding().encodeToString("Bearer good".toByteArray())
        val channel =
            HttpClient
                .newHttpClient()
                .newWebSocketBuilder()
                .subprotocols("roundtrip", auth)
                .buildAsync(URI("ws://localhost:$port/showcase/rooms/lobby/chat"), recorder)
                .get(STUCK_AFTER_SECONDS, TimeUnit.SECONDS)
        val envelope = """{"type":"say","data":{"request_id":"r1","text":""}}"""

        channel.sendText(envelope.replace("\"text\":\"\"", "\"text\":\"${"a".repeat(1_048_576 - envelope.length)}\""), true).get()
        assertTrue(recorder.next().startsWith("""{"type":"accepted""""))
        assertTrue(recorder.next().startsWith("""{"type":"message""""))

        channel.sendText(envelope.replace("\"text\":\"\"", "\"text\":\"${"a".repeat(1_048_577 - envelope.length)}\""), true).get()
        assertEquals("close 1009", recorder.next())
    }
}
