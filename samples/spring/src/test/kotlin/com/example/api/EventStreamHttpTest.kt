package com.example.api

import com.example.api.showcase.eventstreams.ShowcaseEventStreamsController
import com.example.api.showcase.eventstreams.ShowcaseEventStreamsGenerateReportEvent
import com.example.api.showcase.eventstreams.ShowcaseEventStreamsGenerateReportRequest
import com.example.api.showcase.eventstreams.ShowcaseEventStreamsService
import com.example.api.showcase.eventstreams.ShowcaseEventStreamsWatchNotificationsEvent
import com.example.api.showcase.eventstreams.ShowcaseEventStreamsWatchNotificationsRequest
import com.example.api.showcase.eventstreams.models.ReportProgress
import com.example.api.showcase.eventstreams.models.ReportRow
import com.example.api.showcase.eventstreams.models.ReportSummary
import com.example.api.showcase.shared.EmailNotification
import com.example.api.showcase.shared.NotificationEnvelope
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.awaitCancellation
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.flow
import kotlinx.coroutines.flow.flowOf
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.withTimeout
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.Test
import org.springframework.beans.factory.annotation.Value
import org.springframework.boot.SpringBootConfiguration
import org.springframework.boot.autoconfigure.EnableAutoConfiguration
import org.springframework.boot.builder.SpringApplicationBuilder
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Import
import org.springframework.http.HttpHeaders
import org.springframework.http.HttpStatus
import org.springframework.http.HttpStatusCode
import org.springframework.http.MediaType
import org.springframework.web.server.ResponseStatusException
import java.io.IOException
import java.net.Socket
import java.net.URI
import java.net.http.HttpClient
import java.net.http.HttpRequest
import java.net.http.HttpResponse
import java.util.concurrent.TimeUnit
import kotlin.time.Instant

@SpringBootTest(
    classes = [EventStreamHttpTest.App::class],
    webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT,
    properties = [
        "generated.event-streams.keep-alive-interval=100ms",
        "spring.mvc.async.request-timeout=500ms",
    ],
)
class EventStreamHttpTest {
    @Value("\${local.server.port}")
    var port: Int = 0

    @SpringBootConfiguration
    @EnableAutoConfiguration
    @Import(ShowcaseEventStreamsController::class, GeneratedEventStreamEncoder::class, GeneratedSerializationConfiguration::class)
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
        fun service(): ShowcaseEventStreamsService = ShowcaseService
    }

    class StreamLifecycle {
        @Volatile
        var cancelled = CompletableDeferred<Unit>()
    }

    object ShowcaseService : ShowcaseEventStreamsService {
        val lifecycle = StreamLifecycle()

        override suspend fun watchNotifications(
            request: ShowcaseEventStreamsWatchNotificationsRequest,
        ): GeneratedResponse<Flow<StreamMessage<ShowcaseEventStreamsWatchNotificationsEvent>>> {
            val nextId = (request.lastEventId?.toLong() ?: 0) + 1
            val events: Flow<StreamMessage<ShowcaseEventStreamsWatchNotificationsEvent>> =
                when (request.channel) {
                    "missing" -> {
                        throw ResponseStatusException(HttpStatus.NOT_FOUND)
                    }

                    "slow" -> {
                        flow {
                            emit(StreamMessage(ShowcaseEventStreamsWatchNotificationsEvent.Heartbeat))
                            delay(1_500)
                            emit(StreamMessage(ShowcaseEventStreamsWatchNotificationsEvent.Heartbeat))
                        }
                    }

                    "live" -> {
                        flow {
                            try {
                                emit(StreamMessage(ShowcaseEventStreamsWatchNotificationsEvent.Heartbeat))
                                awaitCancellation()
                            } finally {
                                lifecycle.cancelled.complete(Unit)
                            }
                        }
                    }

                    else -> {
                        flowOf(
                            StreamMessage(
                                ShowcaseEventStreamsWatchNotificationsEvent.Notification(
                                    NotificationEnvelope.Email(payload = EmailNotification("e1", "Hi", "Body", listOf("a@example.com"))),
                                ),
                                id = nextId.toString(),
                            ),
                            StreamMessage(ShowcaseEventStreamsWatchNotificationsEvent.Heartbeat),
                        )
                    }
                }
            return GeneratedResponse(events)
        }

        override suspend fun generateReport(
            request: ShowcaseEventStreamsGenerateReportRequest,
        ): GeneratedResponse<Flow<ShowcaseEventStreamsGenerateReportEvent>> {
            val progress = ShowcaseEventStreamsGenerateReportEvent.Progress(ReportProgress(50.0))
            return when (request.body.query) {
                "teapot" -> {
                    GeneratedResponse(flowOf(progress), status = HttpStatusCode.valueOf(418))
                }

                "typed" -> {
                    GeneratedResponse(flowOf(progress), headers = HttpHeaders().apply { contentType = MediaType.TEXT_PLAIN })
                }

                "invalid" -> {
                    GeneratedResponse(flowOf(progress, ShowcaseEventStreamsGenerateReportEvent.Progress(ReportProgress(Double.NaN))))
                }

                "timeout" -> {
                    GeneratedResponse(
                        flow {
                            emit(progress)
                            withTimeout(50) { awaitCancellation() }
                        },
                    )
                }

                "failing" -> {
                    GeneratedResponse(
                        flow {
                            emit(progress)
                            error("report failed")
                        },
                    )
                }

                else -> {
                    GeneratedResponse(
                        flowOf(
                            progress,
                            ShowcaseEventStreamsGenerateReportEvent.RowReady(ReportRow(1, "alpha")),
                            ShowcaseEventStreamsGenerateReportEvent.Completed(
                                ReportSummary(rowCount = 1, completedAt = Instant.parse("2026-01-02T03:04:05Z")),
                            ),
                        ),
                    )
                }
            }
        }
    }

    private val client = HttpClient.newHttpClient()

    private fun watch(
        channel: String? = null,
        lastEventId: String? = null,
    ): HttpResponse<java.util.stream.Stream<String>> {
        val query = channel?.let { "?channel=$it" } ?: ""
        val request =
            HttpRequest
                .newBuilder(URI("http://localhost:$port/showcase/events/notifications$query"))
                .header("Accept", "text/event-stream")
                .apply { lastEventId?.let { header("Last-Event-ID", it) } }
                .build()
        return client.send(request, HttpResponse.BodyHandlers.ofLines())
    }

    private fun report(
        query: String,
        authorization: String = "Bearer good",
    ): HttpResponse<java.util.stream.Stream<String>> {
        val request =
            HttpRequest
                .newBuilder(URI("http://localhost:$port/showcase/events/reports"))
                .header("Accept", "text/event-stream")
                .header("Content-Type", "application/json")
                .header("Authorization", authorization)
                .POST(HttpRequest.BodyPublishers.ofString("""{"query":"$query"}"""))
                .build()
        return client.send(request, HttpResponse.BodyHandlers.ofLines())
    }

    @Test
    fun framesEventsWithWireNamesJsonDataAndStreamHeaders() {
        val response = report("ok")

        assertEquals(200, response.statusCode())
        assertTrue(response.headers().firstValue("Content-Type").get().startsWith("text/event-stream"))
        assertEquals("no-cache", response.headers().firstValue("Cache-Control").get())
        assertEquals("no", response.headers().firstValue("X-Accel-Buffering").get())
        assertEquals(
            listOf(
                "event: progress",
                "data: {\"percent\":50.0}",
                "",
                "event: row_ready",
                "data: {\"index\":1,\"value\":\"alpha\"}",
                "",
                "event: completed",
                "data: {\"row_count\":1,\"completed_at\":\"2026-01-02T03:04:05Z\"}",
                "",
            ),
            response.body().toList(),
        )
    }

    @Test
    fun resumableStreamsWriteIdsAndDataLessEventsWithAnEmptyDataLine() {
        val response = watch(lastEventId = "41")

        assertEquals(200, response.statusCode())
        assertEquals(
            listOf(
                "event: notification",
                "id: 42",
                "data: {\"visibility\":\"public\",\"payload\":{\"id\":\"e1\",\"subject\":\"Hi\",\"body\":\"Body\",\"recipients\":[\"a@example.com\"]},\"channel\":\"email\"}",
                "",
                "event: heartbeat",
                "data:",
                "",
            ),
            response.body().toList(),
        )
    }

    @Test
    fun streamsIncrementallyAndOutlivesTheAsyncRequestTimeout() {
        val start = System.nanoTime()
        val response = watch(channel = "slow")
        val arrivals =
            response
                .body()
                .map { it to (System.nanoTime() - start) / 1_000_000 }
                .toList()
                .filter { (line, _) -> line.startsWith("event:") }

        assertEquals(listOf("event: heartbeat", "event: heartbeat"), arrivals.map { it.first })
        assertTrue(arrivals.last().second - arrivals.first().second >= 1_000, "first event arrived before the stream ended: $arrivals")
    }

    @Test
    fun sendsKeepAliveCommentsWhileTheStreamIsIdle() {
        val lines = watch(channel = "live").body().iterator()

        assertEquals(listOf("event: heartbeat", "data:", ""), List(3) { lines.next() })
        assertEquals(listOf(": keep-alive", ""), List(2) { lines.next() })
    }

    @Test
    fun handlerContentTypeDoesNotOverrideTheEventStreamType() {
        val response = report("typed")

        assertEquals(200, response.statusCode())
        assertTrue(response.headers().firstValue("Content-Type").get().startsWith("text/event-stream"))
    }

    @Test
    fun preStreamErrorsKeepTheirExistingResponses() {
        assertEquals(401, report("ok", authorization = "Bearer bad").statusCode())
        assertEquals(404, watch(channel = "missing").statusCode())
        assertEquals(500, report("teapot").statusCode())
    }

    @Test
    fun invalidEventAbortsTheConnectionAfterEarlierEvents() {
        val lines = report("invalid").body().iterator()

        assertEquals(listOf("event: progress", "data: {\"percent\":50.0}", ""), List(3) { lines.next() })
        assertAborted { lines.forEachRemaining {} }
    }

    @Test
    fun handlerErrorAbortsTheConnectionAfterEarlierEvents() {
        val lines = report("failing").body().iterator()

        assertEquals(listOf("event: progress", "data: {\"percent\":50.0}", ""), List(3) { lines.next() })
        assertAborted { lines.forEachRemaining {} }
    }

    @Test
    fun aTimeoutInTheHandlerFlowAbortsTheConnectionAfterEarlierEvents() {
        val lines = report("timeout").body().iterator()

        assertEquals(listOf("event: progress", "data: {\"percent\":50.0}", ""), List(3) { lines.next() })
        assertAborted { lines.forEachRemaining {} }
    }

    @Test
    fun clientDisconnectCancelsTheHandlerFlow() {
        ShowcaseService.lifecycle.cancelled = CompletableDeferred()
        Socket("localhost", port).use { socket ->
            socket.getOutputStream().write(
                "GET /showcase/events/notifications?channel=live HTTP/1.1\r\nHost: localhost\r\nAccept: text/event-stream\r\n\r\n".toByteArray(),
            )
            val reader = socket.getInputStream().bufferedReader()
            while (reader.readLine() != "event: heartbeat") {
                // Skip the status line, headers and chunk sizes.
            }
        }
        runBlocking { withTimeout(STUCK_AFTER_SECONDS * 1_000) { ShowcaseService.lifecycle.cancelled.await() } }
    }

    @Test
    fun shutdownEndsOpenStreamsBeforeGracefulShutdownWaitsForThem() {
        val context =
            SpringApplicationBuilder(App::class.java)
                .properties("server.port=0", "server.shutdown=graceful", "spring.lifecycle.timeout-per-shutdown-phase=2m")
                .run()
        val port = context.environment.getProperty("local.server.port")
        val lines =
            client
                .send(
                    HttpRequest.newBuilder(URI("http://localhost:$port/showcase/events/notifications?channel=live")).build(),
                    HttpResponse.BodyHandlers.ofLines(),
                ).body()
                .iterator()
        assertEquals("event: heartbeat", lines.next())

        val start = System.nanoTime()
        context.close()

        assertTrue((System.nanoTime() - start) / 1_000_000_000 < STUCK_AFTER_SECONDS, "shutdown waited for the open stream")
        // Fails when the stream was aborted instead of ended.
        lines.forEachRemaining {}
    }

    @Test
    fun aStreamThatOpensAfterTheApplicationBeganToStopEnds() {
        val context = SpringApplicationBuilder(App::class.java).properties("server.port=0").run()
        val port = context.environment.getProperty("local.server.port")
        context.getBean(GeneratedEventStreamEncoder::class.java).stop()

        val response =
            client
                .sendAsync(
                    HttpRequest.newBuilder(URI("http://localhost:$port/showcase/events/notifications?channel=live")).build(),
                    HttpResponse.BodyHandlers.ofString(),
                ).get(STUCK_AFTER_SECONDS, TimeUnit.SECONDS)

        assertEquals("", response.body())
        context.close()
    }

    private fun assertAborted(read: () -> Unit) {
        val failure = runCatching(read).exceptionOrNull()
        assertTrue(generateSequence(failure) { it.cause }.any { it is IOException }, "expected an aborted connection, got $failure")
    }
}
