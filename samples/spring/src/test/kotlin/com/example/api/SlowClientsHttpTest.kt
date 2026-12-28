package com.example.api

import com.example.api.showcase.eventstreams.ShowcaseEventStreamsController
import com.example.api.showcase.eventstreams.ShowcaseEventStreamsGenerateReportEvent
import com.example.api.showcase.eventstreams.ShowcaseEventStreamsGenerateReportRequest
import com.example.api.showcase.eventstreams.ShowcaseEventStreamsService
import com.example.api.showcase.eventstreams.ShowcaseEventStreamsWatchNotificationsEvent
import com.example.api.showcase.eventstreams.ShowcaseEventStreamsWatchNotificationsRequest
import com.example.api.showcase.shared.EmailNotification
import com.example.api.showcase.shared.NotificationEnvelope
import com.example.api.showcase.websockets.ShowcaseWebSocketsChatClientMessage
import com.example.api.showcase.websockets.ShowcaseWebSocketsChatRequest
import com.example.api.showcase.websockets.ShowcaseWebSocketsChatServerMessage
import com.example.api.showcase.websockets.ShowcaseWebSocketsController
import com.example.api.showcase.websockets.ShowcaseWebSocketsService
import com.example.api.showcase.websockets.models.ChatMember
import jakarta.servlet.DispatcherType
import jakarta.servlet.http.HttpServletRequest
import jakarta.servlet.http.HttpServletResponse
import kotlinx.coroutines.awaitCancellation
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.flow
import org.junit.jupiter.api.AfterEach
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.BeforeEach
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Value
import org.springframework.boot.SpringBootConfiguration
import org.springframework.boot.autoconfigure.EnableAutoConfiguration
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Import
import org.springframework.web.servlet.HandlerInterceptor
import org.springframework.web.servlet.config.annotation.InterceptorRegistry
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer
import java.io.IOException
import java.net.InetSocketAddress
import java.net.Socket
import java.util.concurrent.atomic.AtomicInteger

/**
 * More than the threads that slow clients could take: the 50 request threads of the test and the 64 threads of `Dispatchers.IO`.
 * Not many more, because the kernel keeps what they do not read, about 1 MB each on macOS. All processes share that memory, and once
 * it is used up, no connection on the computer receives anything.
 */
private const val SLOW_CLIENTS = 70

/** Tells a server that is stuck from a slow computer, where a second of work can take many. */
private const val STUCK_AFTER_SECONDS = 30

private const val FLOOD_STREAM = "/showcase/events/notifications?channel=flood"
private const val IDLE_STREAM = "/showcase/events/notifications?channel=idle"
private const val HUGE_STREAM = "/showcase/events/notifications?channel=huge"
private const val FLOOD_CHANNEL = "/showcase/rooms/flood/chat"
private const val IDLE_CHANNEL = "/showcase/rooms/idle/chat"

/** How many flooding `Flow`s were collected and ended. */
object Floods {
    val started = AtomicInteger()
    val ended = AtomicInteger()

    fun reset() {
        started.set(0)
        ended.set(0)
    }

    fun <T> of(message: T): Flow<T> =
        flow {
            started.incrementAndGet()
            try {
                while (true) emit(message)
            } finally {
                ended.incrementAndGet()
            }
        }
}

private object FloodingEventStreams : ShowcaseEventStreamsService {
    private fun email(size: Int) =
        StreamMessage<ShowcaseEventStreamsWatchNotificationsEvent>(
            ShowcaseEventStreamsWatchNotificationsEvent.Notification(
                NotificationEnvelope.Email(payload = EmailNotification("e1", "Hi", "x".repeat(size), emptyList())),
            ),
        )

    override suspend fun watchNotifications(
        request: ShowcaseEventStreamsWatchNotificationsRequest,
    ): GeneratedResponse<Flow<StreamMessage<ShowcaseEventStreamsWatchNotificationsEvent>>> =
        GeneratedResponse(
            when (request.channel) {
                "flood" -> {
                    Floods.of(email(size = 50_000))
                }

                "huge" -> {
                    Floods.of(email(size = 8_000_000))
                }

                else -> {
                    flow {
                        emit(StreamMessage(ShowcaseEventStreamsWatchNotificationsEvent.Heartbeat))
                        awaitCancellation()
                    }
                }
            },
        )

    override suspend fun generateReport(
        request: ShowcaseEventStreamsGenerateReportRequest,
    ): GeneratedResponse<Flow<ShowcaseEventStreamsGenerateReportEvent>> = error("not used")
}

private object FloodingChannels : ShowcaseWebSocketsService {
    private fun typing(nickname: String): ShowcaseWebSocketsChatServerMessage =
        ShowcaseWebSocketsChatServerMessage.MemberTyping(ChatMember(nickname))

    override suspend fun chat(
        request: ShowcaseWebSocketsChatRequest,
        incoming: Flow<ShowcaseWebSocketsChatClientMessage>,
    ): Flow<ShowcaseWebSocketsChatServerMessage> =
        if (request.roomId == "flood") {
            Floods.of(typing("x".repeat(50_000)))
        } else {
            flow {
                emit(typing("ann"))
                awaitCancellation()
            }
        }
}

/** Clients on plain sockets, so that a test decides whether anything reads the response. */
private class RawClients(
    private val port: Int,
) : AutoCloseable {
    private val sockets = mutableListOf<Socket>()

    fun open(path: String): Socket {
        val socket = Socket().apply { receiveBufferSize = 4_096 }
        sockets += socket
        socket.connect(InetSocketAddress("localhost", port))
        val upgrade =
            if (path.startsWith("/showcase/rooms")) {
                "Connection: Upgrade\r\nUpgrade: websocket\r\nSec-WebSocket-Version: 13\r\nSec-WebSocket-Key: dGhlIHNhbXBsZSBub25jZQ==\r\n"
            } else {
                ""
            }
        socket.getOutputStream().write("GET $path HTTP/1.1\r\nHost: localhost\r\nAuthorization: Bearer good\r\n$upgrade\r\n".toByteArray())
        return socket
    }

    /** Fails unless [text] arrives on a new connection. */
    fun assertReceives(
        path: String,
        text: String,
    ) {
        val socket = open(path).apply { soTimeout = STUCK_AFTER_SECONDS * 1_000 }
        val received = StringBuilder()
        val failure =
            runCatching {
                while (text !in received) {
                    val byte = socket.getInputStream().read()
                    if (byte < 0) throw IOException("connection closed")
                    received.append(byte.toChar())
                }
            }.exceptionOrNull()
        assertEquals(null, failure, "waiting for '$text' from $path, received: $received")
    }

    override fun close() = sockets.forEach(Socket::close)
}

private fun waitUntil(
    what: String,
    condition: () -> Boolean,
) {
    val deadline = System.nanoTime() + STUCK_AFTER_SECONDS * 1_000_000_000L
    while (!condition()) {
        assertTrue(System.nanoTime() < deadline, "not within $STUCK_AFTER_SECONDS s: $what")
        Thread.sleep(20)
    }
}

/** Clients that stop reading must not hold up any other client. The limits that end their connections are too long to help. */
@SpringBootTest(
    classes = [SlowClientsHttpTest.App::class],
    webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT,
    properties = [
        "server.tomcat.threads.max=50",
        "server.tomcat.connection-timeout=5m",
        "generated.message-channels.send-timeout=5m",
    ],
)
class SlowClientsHttpTest {
    @Value("\${local.server.port}")
    var port: Int = 0

    @SpringBootConfiguration
    @EnableAutoConfiguration
    @Import(
        ShowcaseEventStreamsController::class,
        ShowcaseWebSocketsController::class,
        GeneratedEventStreamEncoder::class,
        GeneratedMessageChannels::class,
        GeneratedSerializationConfiguration::class,
    )
    class App {
        @Bean
        fun security(): GeneratedSecurityMiddleware = AllowAllGeneratedSecurityMiddleware()

        @Bean
        fun eventStreams(): ShowcaseEventStreamsService = FloodingEventStreams

        @Bean
        fun channels(): ShowcaseWebSocketsService = FloodingChannels
    }

    private lateinit var clients: RawClients

    @BeforeEach
    fun connect() {
        Floods.reset()
        clients = RawClients(port)
    }

    @AfterEach
    fun disconnect() {
        clients.close()
        waitUntil("disconnecting cancels every Flow") { Floods.ended.get() == Floods.started.get() }
    }

    @Test
    fun eventStreamClientsThatNeverReadDoNotStallOthers() = assertOthersAreServedNextTo(FLOOD_STREAM)

    @Test
    fun messageChannelClientsThatNeverReadDoNotStallOthers() = assertOthersAreServedNextTo(FLOOD_CHANNEL)

    private fun assertOthersAreServedNextTo(slowPath: String) {
        repeat(SLOW_CLIENTS) { clients.open(slowPath) }
        waitUntil("$SLOW_CLIENTS slow clients are served") { Floods.started.get() == SLOW_CLIENTS }

        clients.assertReceives(IDLE_STREAM, "event: heartbeat")
        clients.assertReceives(IDLE_CHANNEL, """{"type":"member_typing","data":{"nickname":"ann"}}""")
        assertEquals(0, Floods.ended.get())
    }
}

/** Not even the first event of a stream may be written on a request thread, which every operation needs. */
@SpringBootTest(
    classes = [SlowClientsHttpTest.App::class, SlowClientsRequestThreadsHttpTest.SlowDispatch::class],
    webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT,
    properties = ["server.tomcat.threads.max=2"],
)
class SlowClientsRequestThreadsHttpTest {
    @Value("\${local.server.port}")
    var port: Int = 0

    /** Delays the dispatch that opens a stream, as a busy server does. */
    class SlowDispatch : HandlerInterceptor, WebMvcConfigurer {
        override fun addInterceptors(registry: InterceptorRegistry) {
            registry.addInterceptor(this)
        }

        override fun preHandle(
            request: HttpServletRequest,
            response: HttpServletResponse,
            handler: Any,
        ): Boolean {
            if (request.dispatcherType == DispatcherType.ASYNC) Thread.sleep(300)
            return true
        }
    }

    @Test
    fun eventsThatDoNotFitTheSocketBufferDoNotHoldRequestThreads() {
        Floods.reset()
        RawClients(port).use { clients ->
            repeat(6) { clients.open(HUGE_STREAM) }
            waitUntil("the slow clients are served") { Floods.started.get() == 6 }

            clients.assertReceives(IDLE_STREAM, "event: heartbeat")
        }
        waitUntil("disconnecting cancels every Flow") { Floods.ended.get() == Floods.started.get() }
    }
}

@SpringBootTest(
    classes = [SlowClientsHttpTest.App::class],
    webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT,
    properties = ["server.tomcat.connection-timeout=1s", "generated.message-channels.send-timeout=1s"],
)
class SendTimeoutHttpTest {
    @Value("\${local.server.port}")
    var port: Int = 0

    @Test
    fun anEventThatMakesNoProgressEndsTheStream() = assertEndsStalledConnection(FLOOD_STREAM)

    @Test
    fun aMessageThatIsNotSentInTimeEndsTheChannel() = assertEndsStalledConnection(FLOOD_CHANNEL)

    private fun assertEndsStalledConnection(path: String) {
        Floods.reset()
        RawClients(port).use { clients ->
            val socket = clients.open(path)
            waitUntil("the Flow is collected") { Floods.started.get() == 1 }
            waitUntil("the Flow is cancelled") { Floods.ended.get() == 1 }

            socket.soTimeout = 5_000
            val end =
                runCatching {
                    val buffer = ByteArray(65_536)
                    while (socket.getInputStream().read(buffer) >= 0) {
                        // Skip what was sent before the client stalled the connection.
                    }
                }.exceptionOrNull()
            assertTrue(end == null || end.message == "Connection reset", "expected the connection to end, got $end")
        }
    }
}
