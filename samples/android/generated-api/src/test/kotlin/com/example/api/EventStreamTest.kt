package com.example.api

import com.example.api.showcase.eventstreams.GenerateReportOperation
import com.example.api.showcase.eventstreams.ShowcaseEventStreamsApi
import com.example.api.showcase.eventstreams.ShowcaseEventStreamsApiService
import com.example.api.showcase.eventstreams.WatchNotificationsOperation
import com.example.api.showcase.eventstreams.models.ReportFailure
import com.example.api.showcase.eventstreams.models.ReportProgress
import com.example.api.showcase.eventstreams.models.ReportRequest
import com.example.api.showcase.eventstreams.models.ReportRow
import com.example.api.showcase.eventstreams.models.ReportSummary
import com.example.api.testing.ShowcaseEventStreamsApiMock
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.cancelAndJoin
import kotlinx.coroutines.flow.MutableSharedFlow
import kotlinx.coroutines.flow.SharedFlow
import kotlinx.coroutines.flow.flowOf
import kotlinx.coroutines.flow.toList
import kotlinx.coroutines.launch
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.withTimeout
import okhttp3.Call
import okhttp3.EventListener
import okhttp3.OkHttpClient
import okhttp3.mockwebserver.MockResponse
import okhttp3.mockwebserver.MockWebServer
import okhttp3.mockwebserver.SocketPolicy
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.koin.dsl.koinApplication
import java.util.concurrent.TimeUnit
import java.util.concurrent.atomic.AtomicInteger
import kotlin.time.Duration
import kotlin.time.Duration.Companion.microseconds
import kotlin.time.Duration.Companion.milliseconds
import kotlin.time.Duration.Companion.seconds
import kotlin.time.Instant

class EventStreamTest {
    private lateinit var server: MockWebServer
    private val canceledCalls = AtomicInteger()
    private val httpClient =
        OkHttpClient
            .Builder()
            .eventListener(
                object : EventListener() {
                    override fun canceled(call: Call) {
                        canceledCalls.incrementAndGet()
                    }
                },
            ).build()

    @Before fun setUp() {
        server = MockWebServer()
        server.start()
    }

    @After fun tearDown() {
        server.shutdown()
        httpClient.dispatcher.executorService.shutdown()
        httpClient.connectionPool.evictAll()
    }

    private fun service(
        key: String? = "Bearer token",
        idleTimeout: Duration = 60.seconds,
    ) = ShowcaseEventStreamsApiService(
        createRestClient(
            httpClient = httpClient,
            baseUrlProvider = BaseUrlProvider { server.url("/").toString() },
            apiKeyProvider = ApiKeyProvider { key },
            eventStreamIdleTimeout = idleTimeout,
        ),
    )

    private fun eventStream(body: String) =
        MockResponse()
            .setResponseCode(200)
            .setHeader("Content-Type", "text/event-stream")
            .setBody(body)

    @Test fun reportStreamDecodesEveryDeclaredEventIntoTheSumType() =
        runBlocking {
            server.enqueue(
                eventStream(
                    "event: progress\ndata: {\"percent\":50.0}\n\n" +
                        "event: row_ready\ndata: {\"index\":1,\"value\":\"a\"}\n\n" +
                        "event: failed\ndata: {\"code\":\"E1\",\"message\":\"slow\"}\n\n" +
                        "event: completed\ndata: {\"row_count\":1,\"completed_at\":\"2026-12-19T10:00:00Z\"}\n\n",
                ),
            )
            val events = service().generateReport(body = ReportRequest(query = "sales")).toList()
            assertEquals(
                listOf(
                    GenerateReportOperation.Event.Progress(ReportProgress(percent = 50.0)),
                    GenerateReportOperation.Event.RowReady(ReportRow(index = 1, value = "a")),
                    GenerateReportOperation.Event.Failed(ReportFailure(code = "E1", message = "slow")),
                    GenerateReportOperation.Event.Completed(
                        ReportSummary(rowCount = 1, completedAt = Instant.parse("2026-12-19T10:00:00Z")),
                    ),
                ),
                events,
            )
            val request = server.takeRequest()
            assertEquals("POST", request.method)
            assertEquals("/showcase/events/reports", request.path)
            assertEquals("Bearer token", request.getHeader("Authorization"))
            assertEquals("text/event-stream", request.getHeader("Accept"))
            assertEquals("{\"query\":\"sales\"}", request.body.readUtf8())
            assertEquals("A stream the server closes completes without cancelling the call", 0, canceledCalls.get())
        }

    @Test fun parserFollowsWhatwgFramingAndSkipsUndeclaredEvents() =
        runBlocking {
            server.enqueue(
                eventStream(
                    ": keep-alive\r\n\r\n" +
                        "retry: 10\r\n" +
                        "event: progress\r\ndata: {\"percent\":\r\ndata:10.0}\r\n\r\n" +
                        "data: {\"percent\":11.0}\n\n" +
                        "event: debug\ndata: {}\n\n" +
                        "event: progress\rdata:{\"percent\":12.0}\r\r" +
                        "event: progress\n\n" +
                        "event: progress\ndata: {\"percent\":13.0}\n",
                ),
            )
            val events = service().generateReport(body = ReportRequest(query = "sales")).toList()
            assertEquals(
                listOf(
                    GenerateReportOperation.Event.Progress(ReportProgress(percent = 10.0)),
                    GenerateReportOperation.Event.Progress(ReportProgress(percent = 12.0)),
                ),
                events,
            )
        }

    @Test fun resumableStreamCarriesIdsForwardAndSendsLastEventId() =
        runBlocking {
            server.enqueue(
                eventStream(
                    "id: 7\nevent: heartbeat\ndata:\n\n" +
                        "event: heartbeat\ndata\n\n" +
                        "id\nevent: heartbeat\ndata:\n\n",
                ),
            )
            val messages = service().watchNotifications(channel = "ops", lastEventId = "6").toList()
            assertEquals(
                listOf(
                    StreamMessage(WatchNotificationsOperation.Event.Heartbeat, "7"),
                    StreamMessage(WatchNotificationsOperation.Event.Heartbeat, "7"),
                    StreamMessage(WatchNotificationsOperation.Event.Heartbeat, null),
                ),
                messages,
            )
            val request = server.takeRequest()
            assertEquals("/showcase/events/notifications?channel=ops", request.path)
            assertEquals("6", request.getHeader("Last-Event-ID"))
        }

    @Test fun anEmptyLastEventIdIsNotSent() =
        runBlocking {
            server.enqueue(eventStream(""))
            service().watchNotifications(channel = "ops", lastEventId = "").toList()
            assertNull(server.takeRequest().getHeader("Last-Event-ID"))
        }

    @Test fun streamStripsOneLeadingByteOrderMark() =
        runBlocking {
            server.enqueue(eventStream("\uFEFFevent: progress\ndata: {\"percent\":5.0}\n\n"))
            val events = service().generateReport(body = ReportRequest(query = "sales")).toList()
            assertEquals(listOf(GenerateReportOperation.Event.Progress(ReportProgress(percent = 5.0))), events)
        }

    @Test fun idFieldContainingNulIsIgnored() =
        runBlocking {
            server.enqueue(
                eventStream(
                    "id: 5\nevent: heartbeat\ndata:\n\n" +
                        "id: 6\u0000x\nevent: heartbeat\ndata:\n\n",
                ),
            )
            val messages = service().watchNotifications().toList()
            assertEquals(
                listOf(
                    StreamMessage(WatchNotificationsOperation.Event.Heartbeat, "5"),
                    StreamMessage(WatchNotificationsOperation.Event.Heartbeat, "5"),
                ),
                messages,
            )
        }

    @Test fun streamIsColdAndThrowsPreStreamErrorsFromCollect() =
        runBlocking {
            server.enqueue(MockResponse().setResponseCode(401).setBody("{\"error\":\"unauthorized\"}"))
            val events = service().watchNotifications()
            assertEquals(0, server.requestCount)
            val failure = runCatching { events.toList() }.exceptionOrNull()
            assertTrue("Unexpected failure: $failure", failure is ApiError.UnexpectedStatusCode)
            val status = failure as ApiError.UnexpectedStatusCode
            assertEquals(401, status.statusCode)
            assertEquals("{\"error\":\"unauthorized\"}", status.response?.body?.decodeToString())
            assertEquals(1, server.requestCount)
        }

    @Test fun missingCredentialsFailFromCollectBeforeNetwork() =
        runBlocking {
            val failure = runCatching { service(key = null).generateReport(body = ReportRequest(query = "q")).toList() }
            assertEquals(ApiError.ApiKeyRequired, failure.exceptionOrNull())
            assertEquals(0, server.requestCount)
        }

    @Test fun undecodableDeclaredEventEndsTheStreamWithDecodingError() =
        runBlocking {
            server.enqueue(
                eventStream(
                    "event: progress\ndata: {\"percent\":1.0}\n\n" +
                        "event: progress\ndata: {\"percent\":\"bad\"}\n\n" +
                        "event: progress\ndata: {\"percent\":2.0}\n\n",
                ),
            )
            val received = mutableListOf<GenerateReportOperation.Event>()
            val failure =
                runCatching {
                    service().generateReport(body = ReportRequest(query = "q")).collect { received += it }
                }.exceptionOrNull()
            assertTrue("Unexpected failure: $failure", failure is ApiError.Decoding)
            assertEquals(listOf(GenerateReportOperation.Event.Progress(ReportProgress(percent = 1.0))), received)
        }

    @Test fun abortedConnectionEndsTheStreamWithTransportError() =
        runBlocking {
            server.enqueue(
                eventStream("event: heartbeat\ndata:\n\n" + ": padding\n".repeat(1_000))
                    .setSocketPolicy(SocketPolicy.DISCONNECT_DURING_RESPONSE_BODY),
            )
            val failure = runCatching { service().watchNotifications().toList() }.exceptionOrNull()
            assertTrue("Unexpected failure: $failure", failure is ApiError.Transport)
        }

    @Test fun cancellingTheCollectorCancelsTheCall() =
        runBlocking {
            val firstEvent = "event: heartbeat\ndata:\n\n"
            server.enqueue(
                eventStream(firstEvent + ": stalled\n")
                    .throttleBody(firstEvent.length.toLong(), 3, TimeUnit.SECONDS),
            )
            val received = CompletableDeferred<StreamMessage<WatchNotificationsOperation.Event>>()
            val collector = launch { service().watchNotifications().collect { received.complete(it) } }
            assertEquals(
                StreamMessage(WatchNotificationsOperation.Event.Heartbeat, null),
                withTimeout(2_000) { received.await() },
            )
            withTimeout(1_000) { collector.cancelAndJoin() }
            assertEquals(1, canceledCalls.get())
        }

    @Test fun mocksRecordStreamCallsAndRequireAHandler() =
        runBlocking {
            val mock = ShowcaseEventStreamsApiMock()
            assertTrue(runCatching { mock.watchNotifications() }.isFailure)
            mock.watchNotificationsHandler = { flowOf(StreamMessage(WatchNotificationsOperation.Event.Heartbeat, "1")) }
            val messages = mock.watchNotifications(channel = "ops", lastEventId = "0").toList()
            assertEquals(listOf(StreamMessage(WatchNotificationsOperation.Event.Heartbeat, "1")), messages)
            assertEquals("0", mock.watchNotificationsCalls.last().lastEventId)
        }

    @Test fun silentStreamFailsWithTransportErrorAfterIdleTimeout() =
        runBlocking {
            val firstEvent = "event: heartbeat\ndata:\n\n"
            server.enqueue(
                eventStream(firstEvent + ": silent\n")
                    .throttleBody(firstEvent.length.toLong(), 3, TimeUnit.SECONDS),
            )
            val received = mutableListOf<StreamMessage<WatchNotificationsOperation.Event>>()
            val failure =
                runCatching {
                    service(idleTimeout = 200.milliseconds).watchNotifications().collect { received += it }
                }.exceptionOrNull()
            assertTrue("Unexpected failure: $failure", failure is ApiError.Transport)
            assertEquals(listOf(StreamMessage(WatchNotificationsOperation.Event.Heartbeat, null)), received)
        }

    @Test fun keepAliveCommentsResetTheIdleTimeout() =
        runBlocking {
            val keepAlive = ": keep-alive\n\n"
            server.enqueue(
                eventStream(keepAlive.repeat(20) + "event: heartbeat\ndata:\n\n")
                    .throttleBody(keepAlive.length.toLong(), 100, TimeUnit.MILLISECONDS),
            )
            val messages = service(idleTimeout = 500.milliseconds).watchNotifications().toList()
            assertEquals(listOf(StreamMessage(WatchNotificationsOperation.Event.Heartbeat, null)), messages)
        }

    @Test fun idleTimeoutBelowOneMillisecondIsRejectedInsteadOfDisablingTheTimeout() {
        val failure =
            runCatching {
                createRestClient(
                    httpClient = httpClient,
                    baseUrlProvider = BaseUrlProvider { server.url("/").toString() },
                    eventStreamIdleTimeout = 500.microseconds,
                )
            }.exceptionOrNull()
        assertTrue("Unexpected failure: $failure", failure is IllegalArgumentException)
    }

    @Test fun idleTimeoutAboveTheOkHttpLimitIsRejectedWithTheAllowedRange() {
        val failure =
            runCatching {
                createRestClient(
                    httpClient = httpClient,
                    baseUrlProvider = BaseUrlProvider { server.url("/").toString() },
                    eventStreamIdleTimeout = Int.MAX_VALUE.milliseconds + 1.milliseconds,
                )
            }.exceptionOrNull()
        assertTrue("Unexpected failure: $failure", failure is IllegalArgumentException)
        assertEquals(
            "eventStreamIdleTimeout must be Duration.INFINITE or between 1 and 2147483647 milliseconds",
            failure?.message,
        )
    }

    @Test fun infiniteIdleTimeoutDisablesTheTimeout() =
        runBlocking {
            server.enqueue(eventStream("event: heartbeat\ndata:\n\n"))
            val messages = service(idleTimeout = Duration.INFINITE).watchNotifications().toList()
            assertEquals(listOf(StreamMessage(WatchNotificationsOperation.Event.Heartbeat, null)), messages)
        }

    @Test fun clientThatDoesNotOverrideStreamFailsWhenCollected() =
        runBlocking {
            val service = ShowcaseEventStreamsApiService(RestClientWithoutStream())
            val failure =
                runCatching {
                    service.generateReport(body = ReportRequest(query = "q")).toList()
                }.exceptionOrNull()
            assertTrue("Unexpected failure: $failure", failure is UnsupportedOperationException)
            assertEquals("event streams need a RestClient that implements stream", failure?.message)
        }

    @Test fun koinResolvesStreamServices() {
        val application =
            koinApplication {
                modules(apiKoinModule(httpClient, BaseUrlProvider { server.url("/").toString() }))
            }
        try {
            assertNotNull(application.koin.get<ShowcaseEventStreamsApi>())
        } finally {
            application.close()
        }
    }
}

/** A hand-written client written before streams existed: it implements the other members and inherits `stream`. */
private class RestClientWithoutStream : RestClient {
    override val errors: SharedFlow<ApiError> = MutableSharedFlow()

    override suspend fun apiKey(): String? = "Bearer token"

    override suspend fun requireApiKey(): String = "Bearer token"

    override suspend fun execute(
        request: ApiRequestConvertible,
        validStatusCodes: Set<Int>,
    ): ApiResponse = error("not used by this test")

    override suspend fun <T> execute(
        request: ApiRequestConvertible,
        responseType: ApiResponseType<T>,
        validStatusCodes: Set<Int>,
    ): ApiOperationResult<T> = error("not used by this test")

    override suspend fun <T> upload(
        request: ApiRequestConvertible,
        progress: ApiProgress?,
        responseType: ApiResponseType<T>,
        validStatusCodes: Set<Int>,
    ): ApiOperationResult<T> = error("not used by this test")

    override suspend fun upload(
        request: ApiRequestConvertible,
        progress: ApiProgress?,
        validStatusCodes: Set<Int>,
    ): ApiResponse = error("not used by this test")

    override suspend fun <T> postMultipart(
        request: ApiRequestConvertible,
        progress: ApiProgress?,
        responseType: ApiResponseType<T>,
        validStatusCodes: Set<Int>,
    ): ApiOperationResult<T> = error("not used by this test")

    override suspend fun postMultipart(
        request: ApiRequestConvertible,
        progress: ApiProgress?,
        validStatusCodes: Set<Int>,
    ): ApiResponse = error("not used by this test")
}
