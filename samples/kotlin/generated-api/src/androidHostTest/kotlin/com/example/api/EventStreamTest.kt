package com.example.api

import com.example.api.showcase.eventstreams.GenerateReportOperation
import com.example.api.showcase.eventstreams.ShowcaseEventStreamsApiService
import com.example.api.showcase.eventstreams.WatchNotificationsOperation
import com.example.api.showcase.eventstreams.models.ReportFailure
import com.example.api.showcase.eventstreams.models.ReportProgress
import com.example.api.showcase.eventstreams.models.ReportRequest
import com.example.api.showcase.eventstreams.models.ReportRow
import com.example.api.showcase.eventstreams.models.ReportSummary
import com.example.api.showcase.shared.NotificationEnvelope
import io.ktor.client.HttpClient
import io.ktor.client.engine.okhttp.OkHttp
import io.ktor.client.network.sockets.SocketTimeoutException
import io.ktor.client.plugins.contentnegotiation.ContentNegotiation
import io.ktor.http.ContentType
import io.ktor.http.HttpStatusCode
import io.ktor.serialization.kotlinx.json.json
import io.ktor.server.cio.CIO
import io.ktor.server.engine.EmbeddedServer
import io.ktor.server.engine.embeddedServer
import io.ktor.server.request.receiveText
import io.ktor.server.response.respondBytesWriter
import io.ktor.server.response.respondText
import io.ktor.server.routing.Route
import io.ktor.server.routing.RoutingContext
import io.ktor.server.routing.get
import io.ktor.server.routing.post
import io.ktor.server.routing.routing
import io.ktor.utils.io.ByteWriteChannel
import io.ktor.utils.io.writeStringUtf8
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.CoroutineStart
import kotlinx.coroutines.coroutineScope
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableSharedFlow
import kotlinx.coroutines.flow.SharedFlow
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.flow.onEach
import kotlinx.coroutines.flow.toList
import kotlinx.coroutines.launch
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.withTimeout
import kotlinx.serialization.SerializationException
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertIs
import kotlin.test.assertNull
import kotlin.test.assertTrue
import kotlin.time.Duration
import kotlin.time.Duration.Companion.milliseconds
import kotlin.time.Duration.Companion.seconds
import kotlin.time.Instant
import java.util.concurrent.CopyOnWriteArrayList
import java.util.concurrent.atomic.AtomicInteger

/** Exercises generated event-stream clients against a real local HTTP server. */
class EventStreamTest {
    @Test
    fun watchDecodesTheEventSumTypeAndCarriesTheLastEventId() =
        withServer({
            get("/showcase/events/notifications") {
                respondEvents(
                    "id: 1\nevent: notification\ndata: $PUSH_NOTIFICATION\n\n",
                    ": keep-alive\n\n",
                    "event: heartbeat\ndata:\n\n",
                    "id: 2\nevent: heartbeat\ndata\n\n",
                )
            }
        }) { api, _ ->
            val messages = api.watchNotifications(WatchNotificationsOperation.Request()).toList()

            assertEquals(3, messages.size)
            val notification = assertIs<WatchNotificationsOperation.Event.Notification>(messages[0].event)
            val push = assertIs<NotificationEnvelope.Push>(notification.data)
            assertEquals("Build finished", push.payload.title)
            assertEquals("1", messages[0].id)
            assertEquals(StreamMessage(WatchNotificationsOperation.Event.Heartbeat, "1"), messages[1])
            assertEquals(StreamMessage(WatchNotificationsOperation.Event.Heartbeat, "2"), messages[2])
        }

    @Test
    fun generateReportPostsTheBodyWithTheApiKeyAndDecodesEveryEvent() {
        val receivedBody = CompletableDeferred<String>()
        val receivedAuthorization = CompletableDeferred<String?>()
        withServer({
            post("/showcase/events/reports") {
                receivedAuthorization.complete(call.request.headers["Authorization"])
                receivedBody.complete(call.receiveText())
                respondEvents(
                    "event: progress\ndata: {\"percent\":\r\ndata: 50.0}\r\n\r\n",
                    "event: row_ready\rdata: {\"index\":0,\"value\":\"a\"}\r\r",
                    "event: completed\ndata: {\"row_count\":1,\"completed_at\":\"2026-01-02T03:04:05Z\"}\n\n",
                    "event: failed\ndata: {\"code\":\"late\",\"message\":\"too late\"}\n\n",
                )
            }
        }) { api, _ ->
            val events = api.generateReport(GenerateReportOperation.Request(body = ReportRequest(query = "all"))).toList()

            assertEquals(
                listOf(
                    GenerateReportOperation.Event.Progress(ReportProgress(percent = 50.0)),
                    GenerateReportOperation.Event.RowReady(ReportRow(index = 0, value = "a")),
                    GenerateReportOperation.Event.Completed(ReportSummary(rowCount = 1, completedAt = Instant.parse("2026-01-02T03:04:05Z"))),
                    GenerateReportOperation.Event.Failed(ReportFailure(code = "late", message = "too late")),
                ),
                events,
            )
            assertEquals("Bearer test", receivedAuthorization.await())
            assertEquals("""{"query":"all","row_limit":null}""", receivedBody.await())
        }
    }

    @Test
    fun undeclaredEventNamesAreSkipped() =
        withServer({
            get("/showcase/events/notifications") {
                respondEvents(
                    "event: added_later\ndata: {\"unknown\":true}\n\n",
                    "data: a message without an event name\n\n",
                    "event: heartbeat\ndata:\n\n",
                )
            }
        }) { api, _ ->
            val events = api.watchNotifications(WatchNotificationsOperation.Request()).toList().map { it.event }

            assertEquals(listOf<WatchNotificationsOperation.Event>(WatchNotificationsOperation.Event.Heartbeat), events)
        }

    @Test
    fun theConnectionOpensOnCollectAndPreStreamErrorsThrowTheClientError() {
        val requests = AtomicInteger()
        withServer({
            get("/showcase/events/notifications") {
                requests.incrementAndGet()
                call.respondText("""{"error":"gone"}""", ContentType.Application.Json, HttpStatusCode.NotFound)
            }
        }) { api, client ->
            val flow = api.watchNotifications(WatchNotificationsOperation.Request())
            assertEquals(0, requests.get())

            val reportedError = CompletableDeferred<ApiError>()
            coroutineScope {
                val errors = launch(start = CoroutineStart.UNDISPATCHED) { client.errors.collect { reportedError.complete(it) } }
                val error = assertFailsWith<ApiError.UnexpectedStatusCode> { flow.toList() }

                assertEquals(404, error.statusCode)
                assertEquals("""{"error":"gone"}""", error.response?.body?.decodeToString())
                assertEquals(1, requests.get())
                assertEquals(error, reportedError.await())
                errors.cancel()
            }
        }
    }

    @Test
    fun aMissingApiKeyThrowsFromCollect() =
        withServer({}, apiKey = null) { api, _ ->
            val flow = api.generateReport(GenerateReportOperation.Request(body = ReportRequest(query = "all")))

            assertFailsWith<ApiError.ApiKeyRequired> { flow.toList() }
        }

    @Test
    fun aDeclaredEventThatFailsToDecodeEndsTheStreamWithAnError() =
        withServer({
            post("/showcase/events/reports") {
                respondEvents(
                    "event: progress\ndata: {\"percent\":1.0}\n\n",
                    "event: progress\ndata: {\"percent\":\"not a number\"}\n\n",
                    "event: progress\ndata: {\"percent\":2.0}\n\n",
                )
            }
        }) { api, _ ->
            val received = mutableListOf<GenerateReportOperation.Event>()

            assertFailsWith<SerializationException> {
                api.generateReport(GenerateReportOperation.Request(body = ReportRequest(query = "all"))).collect { received += it }
            }
            assertEquals(listOf<GenerateReportOperation.Event>(GenerateReportOperation.Event.Progress(ReportProgress(percent = 1.0))), received)
        }

    @Test
    fun aTransportAbortAfterTheFirstEventFailsTheFlow() {
        val firstEventReceived = CompletableDeferred<Unit>()
        withServer({
            get("/showcase/events/notifications") {
                call.respondBytesWriter(contentType = ContentType.Text.EventStream) {
                    writeStringUtf8("event: heartbeat\ndata:\n\n")
                    flush()
                    // Failing at once can drop the response before the client reads any of it.
                    withTimeout(5.seconds) { firstEventReceived.await() }
                    error("server failure after the first event")
                }
            }
        }) { api, _ ->
            val received = mutableListOf<WatchNotificationsOperation.Event>()

            val failure =
                runCatching {
                    api.watchNotifications(WatchNotificationsOperation.Request()).collect {
                        received += it.event
                        firstEventReceived.complete(Unit)
                    }
                }.exceptionOrNull()

            assertTrue(failure != null && failure !is SerializationException, "expected a transport error, got $failure")
            assertEquals(listOf<WatchNotificationsOperation.Event>(WatchNotificationsOperation.Event.Heartbeat), received)
        }
    }

    @Test
    fun aTransportAbortWhileTheCollectorIsBusyFailsTheFlow() {
        val firstEventReceived = CompletableDeferred<Unit>()
        withServer({
            get("/showcase/events/notifications") {
                call.respondBytesWriter(contentType = ContentType.Text.EventStream) {
                    // The client reads both events at once and holds the second one until the collector is ready.
                    writeEvent("event: heartbeat\ndata:\n\nevent: heartbeat\ndata:\n\n")
                    withTimeout(5.seconds) { firstEventReceived.await() }
                    error("server failure after the first event")
                }
            }
        }) { api, _ ->
            val failure =
                runCatching {
                    api.watchNotifications(WatchNotificationsOperation.Request()).collect {
                        firstEventReceived.complete(Unit)
                        // The connection fails before the client reads again.
                        delay(500)
                    }
                }.exceptionOrNull()

            assertTrue(failure != null, "expected a transport error, got a normal end")
        }
    }

    @Test
    fun eventsArriveIncrementallyBeforeTheServerSendsTheNextOne() {
        val firstEventReceived = CompletableDeferred<Unit>()
        withServer({
            get("/showcase/events/notifications") {
                call.respondBytesWriter(contentType = ContentType.Text.EventStream) {
                    writeEvent("id: 1\nevent: heartbeat\ndata:\n\n")
                    // A buffering client never sees the first event, so this times out.
                    withTimeout(5.seconds) { firstEventReceived.await() }
                    writeEvent("id: 2\nevent: heartbeat\ndata:\n\n")
                }
            }
        }) { api, _ ->
            val ids =
                api
                    .watchNotifications(WatchNotificationsOperation.Request())
                    .onEach { firstEventReceived.complete(Unit) }
                    .toList()
                    .map { it.id }

            assertEquals(listOf<String?>("1", "2"), ids)
        }
    }

    @Test
    fun anIdleStreamOutlivesTheEngineReadTimeout() =
        withServer({
            get("/showcase/events/notifications") {
                call.respondBytesWriter(contentType = ContentType.Text.EventStream) {
                    writeEvent("event: heartbeat\ndata:\n\n")
                    // Longer than OkHttp's default 10 second read timeout.
                    delay(11.seconds)
                    writeEvent("event: heartbeat\ndata:\n\n")
                }
            }
        }) { api, _ ->
            assertEquals(2, api.watchNotifications(WatchNotificationsOperation.Request()).toList().size)
        }

    @Test
    fun aStreamThatStaysSilentLongerThanTheIdleTimeoutFailsWithASocketTimeout() =
        withServer({
            get("/showcase/events/notifications") {
                call.respondBytesWriter(contentType = ContentType.Text.EventStream) {
                    writeEvent("event: heartbeat\ndata:\n\n")
                    delay(5.seconds)
                    writeEvent("event: heartbeat\ndata:\n\n")
                }
            }
        }, eventStreamIdleTimeout = 500.milliseconds) { api, _ ->
            val received = mutableListOf<WatchNotificationsOperation.Event>()

            assertFailsWith<SocketTimeoutException> {
                api.watchNotifications(WatchNotificationsOperation.Request()).collect { received += it.event }
            }
            assertEquals(listOf<WatchNotificationsOperation.Event>(WatchNotificationsOperation.Event.Heartbeat), received)
        }

    @Test
    fun aServerThatWithholdsTheResponseHeadersLongerThanTheIdleTimeoutFailsWithASocketTimeout() =
        withServer({
            get("/showcase/events/notifications") {
                delay(5.seconds)
                respondEvents("event: heartbeat\ndata:\n\n")
            }
        }, eventStreamIdleTimeout = 500.milliseconds) { api, _ ->
            assertFailsWith<SocketTimeoutException> {
                api.watchNotifications(WatchNotificationsOperation.Request()).toList()
            }
        }

    @Test
    fun anInfiniteIdleTimeoutDisablesTheTimeout() =
        withServer({
            get("/showcase/events/notifications") {
                respondEvents("event: heartbeat\ndata:\n\n")
            }
        }, eventStreamIdleTimeout = Duration.INFINITE) { api, _ ->
            assertEquals(1, api.watchNotifications(WatchNotificationsOperation.Request()).toList().size)
        }

    @Test
    fun keepAliveCommentsKeepAStreamAlivePastTheIdleTimeout() =
        withServer({
            get("/showcase/events/notifications") {
                call.respondBytesWriter(contentType = ContentType.Text.EventStream) {
                    writeEvent("event: heartbeat\ndata:\n\n")
                    repeat(15) {
                        delay(100)
                        writeEvent(": keep-alive\n\n")
                    }
                    writeEvent("event: heartbeat\ndata:\n\n")
                }
            }
        }, eventStreamIdleTimeout = 500.milliseconds) { api, _ ->
            assertEquals(2, api.watchNotifications(WatchNotificationsOperation.Request()).toList().size)
        }

    @Test
    fun aRestClientWithoutEventStreamSupportFailsStreamOperationsWithAClearError() =
        runBlocking {
            val flow = ShowcaseEventStreamsApiService(RestClientWithoutEventStreams()).watchNotifications(WatchNotificationsOperation.Request())

            val error = assertFailsWith<UnsupportedOperationException> { flow.toList() }

            assertEquals("event streams need a RestClient that implements eventStream", error.message)
        }

    @Test
    fun cancellingTheCollectorClosesTheConnection() {
        val serverWriteFailed = CompletableDeferred<Throwable>()
        withServer({
            get("/showcase/events/notifications") {
                try {
                    call.respondBytesWriter(contentType = ContentType.Text.EventStream) {
                        while (true) {
                            writeEvent("event: heartbeat\ndata:\n\n")
                            delay(20)
                        }
                    }
                } catch (failure: Throwable) {
                    serverWriteFailed.complete(failure)
                    throw failure
                }
            }
        }) { api, _ ->
            val first = api.watchNotifications(WatchNotificationsOperation.Request()).first()

            assertEquals(WatchNotificationsOperation.Event.Heartbeat, first.event)
            withTimeout(5.seconds) { serverWriteFailed.await() }
        }
    }

    @Test
    fun resumableRequestsSendTheLastEventIdHeader() {
        val lastEventIds = CopyOnWriteArrayList<String?>()
        withServer({
            get("/showcase/events/notifications") {
                lastEventIds += call.request.headers["Last-Event-ID"]
                respondEvents("event: heartbeat\ndata:\n\n")
            }
        }) { api, _ ->
            val resumed = api.watchNotifications(WatchNotificationsOperation.Request(lastEventId = "41")).toList()
            api.watchNotifications(WatchNotificationsOperation.Request()).toList()
            api.watchNotifications(WatchNotificationsOperation.Request(lastEventId = "")).toList()

            assertNull(resumed.single().id)
            assertEquals(listOf("41", null, null), lastEventIds)
        }
    }

    @Test
    fun theParserFollowsTheWhatwgFieldRules() {
        val body =
            "\uFEFFretry: 10\n" +
                "data:first\n" +
                "data:  second\n" +
                "id\n" +
                "\n" +
                "id: 7\n" +
                "event: named\n" +
                "\n" +
                "id: 8\u0000\n" +
                "data: carried\n" +
                "\n" +
                "data: unterminated"
        val parser = ServerSentEventParser()
        val bytes = body.encodeToByteArray()

        // Feed one byte at a time to cover fields, line endings and UTF-8 split across reads.
        val events = bytes.indices.flatMap { index -> parser.parse(byteArrayOf(bytes[index])) }

        assertEquals(
            listOf(
                ServerSentEvent(event = "message", data = "first\n second", id = null),
                ServerSentEvent(event = "message", data = "carried", id = "7"),
            ),
            events,
        )
    }

    @Test
    fun idleTimeoutBelowOneMillisecondIsRejectedInsteadOfFailingEveryRead() {
        val httpClient = HttpClient(OkHttp)
        try {
            val failure =
                assertFailsWith<IllegalArgumentException> {
                    KtorRestClient(
                        httpClient = httpClient,
                        baseUrlProvider = { "http://127.0.0.1" },
                        apiKeyProvider = { null },
                        eventStreamIdleTimeout = Duration.ZERO,
                    )
                }
            assertEquals("eventStreamIdleTimeout must be at least 1 millisecond", failure.message)
        } finally {
            httpClient.close()
        }
    }

    private fun withServer(
        routes: Route.() -> Unit,
        apiKey: String? = "Bearer test",
        eventStreamIdleTimeout: Duration = 60.seconds,
        block: suspend (api: ShowcaseEventStreamsApiService, client: KtorRestClient) -> Unit,
    ) = runBlocking {
        val server: EmbeddedServer<*, *> = embeddedServer(CIO, port = 0) { routing(routes) }.startSuspend(wait = false)
        val httpClient = HttpClient(OkHttp) { install(ContentNegotiation) { json() } }
        try {
            val port = server.engine.resolvedConnectors().first().port
            val client =
                KtorRestClient(
                    httpClient = httpClient,
                    baseUrlProvider = { "http://127.0.0.1:$port" },
                    apiKeyProvider = { apiKey },
                    eventStreamIdleTimeout = eventStreamIdleTimeout,
                )
            withTimeout(20.seconds) { block(ShowcaseEventStreamsApiService(client), client) }
        } finally {
            httpClient.close()
            server.stopSuspend(gracePeriodMillis = 0, timeoutMillis = 1_000)
        }
    }

    private suspend fun RoutingContext.respondEvents(vararg chunks: String) {
        call.respondBytesWriter(contentType = ContentType.Text.EventStream) {
            chunks.forEach { writeEvent(it) }
        }
    }

    private suspend fun ByteWriteChannel.writeEvent(text: String) {
        writeStringUtf8(text)
        flush()
    }

    /** A host-written client from before event streams, which does not override [RestClient.eventStream]. */
    private class RestClientWithoutEventStreams : RestClient {
        override val errors: SharedFlow<ApiError> = MutableSharedFlow()

        override suspend fun apiKey(): String? = null

        override suspend fun requireApiKey(): String = TODO()

        override suspend fun execute(
            request: ApiRequestConvertible,
            validStatusCodes: Set<Int>,
        ): ApiResponse = TODO()

        override suspend fun <T> execute(
            request: ApiRequestConvertible,
            responseType: ApiResponseType<T>,
            validStatusCodes: Set<Int>,
        ): ApiOperationResult<T> = TODO()

        override suspend fun <T> upload(
            request: ApiRequestConvertible,
            progress: ApiProgress?,
            responseType: ApiResponseType<T>,
            validStatusCodes: Set<Int>,
        ): ApiOperationResult<T> = TODO()

        override suspend fun upload(
            request: ApiRequestConvertible,
            progress: ApiProgress?,
            validStatusCodes: Set<Int>,
        ): ApiResponse = TODO()

        override suspend fun <T> postMultipart(
            request: ApiRequestConvertible,
            progress: ApiProgress?,
            responseType: ApiResponseType<T>,
            validStatusCodes: Set<Int>,
        ): ApiOperationResult<T> = TODO()

        override suspend fun postMultipart(
            request: ApiRequestConvertible,
            progress: ApiProgress?,
            validStatusCodes: Set<Int>,
        ): ApiResponse = TODO()
    }

    private companion object {
        const val PUSH_NOTIFICATION =
            """{"channel":"push","visibility":"public","payload":""" +
                """{"id":"n-1","title":"Build finished","body":"ok","custom_data":{}}}"""
    }
}
