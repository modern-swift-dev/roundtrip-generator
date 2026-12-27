package com.example.api

import com.example.api.catalog.products.CatalogProductsApiService
import com.example.api.showcase.eventstreams.ShowcaseEventStreamsApiService
import com.example.api.showcase.eventstreams.models.ReportRequest
import com.example.api.showcase.parameters.ShowcaseParametersApiService
import com.example.api.showcase.transport.ShowcaseTransportApiService
import com.example.api.showcase.websockets.ShowcaseWebSocketsApiService
import com.example.api.tenant.projecttask.TenantProjectTaskApiService
import com.example.api.tenant.projecttask.models.IdentifiedTask
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.CoroutineStart
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.awaitCancellation
import kotlinx.coroutines.cancelAndJoin
import kotlinx.coroutines.flow.toList
import kotlinx.coroutines.launch
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.withTimeout
import okhttp3.OkHttpClient
import okhttp3.mockwebserver.Dispatcher
import okhttp3.mockwebserver.MockResponse
import okhttp3.mockwebserver.MockWebServer
import okhttp3.mockwebserver.RecordedRequest
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertSame
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import java.io.IOException
import java.util.concurrent.CopyOnWriteArrayList

/** Every failed call throws an [ApiError], which the client's [RestClient.errors] publishes once. */
class ErrorsTest {
    private val server = MockWebServer()
    private val httpClient = OkHttpClient()

    @Before
    fun setUp() {
        server.dispatcher =
            object : Dispatcher() {
                override fun dispatch(request: RecordedRequest) = MockResponse().setResponseCode(503)
            }
        server.start()
    }

    @After
    fun tearDown() {
        server.shutdown()
        httpClient.dispatcher.executorService.shutdown()
        httpClient.connectionPool.evictAll()
    }

    @Test
    fun aCollectorThatNeverReturnsDelaysNoCall() =
        runBlocking {
            val client = client()
            val stuck = launch(start = CoroutineStart.UNDISPATCHED) { client.errors.collect { awaitCancellation() } }

            withTimeout(30_000) {
                repeat(200) {
                    val failure = failureOf { CatalogProductsApiService(client).get(productId = "p1") }
                    assertTrue("$failure", failure is ApiError.UnexpectedStatusCode)
                }
            }

            stuck.cancelAndJoin()
        }

    @Test
    fun eachFailureIsAnApiErrorPublishedOnce() {
        val lastPage = PagedResults<IdentifiedTask>(results = emptyList(), next = null)
        val onlyAFile = MultipartBody(mapOf("file" to MultipartBody.Part.bytes(byteArrayOf(1), "a.txt")))
        val noKey = client(apiKey = { null })
        val offline = client(apiKey = { throw IOException("offline") })
        val unreachable = client(baseUrl = "http://127.0.0.1:1/")

        assertPublished<ApiError.MissingRequiredPart>(client()) {
            ShowcaseTransportApiService(it).uploadMultipart(body = onlyAFile)
        }
        assertPublished<ApiError.InvalidUrl>(client()) {
            TenantProjectTaskApiService(it).getNextPageForListOperation(
                currentPage = lastPage,
                tenantId = "t",
                projectId = "p",
            )
        }
        assertPublished<ApiError.InvalidUrl>(client()) {
            TenantProjectTaskApiService(it).getNextPageForListOperation(
                currentPage = lastPage.copy(next = "?page=2"),
                tenantId = "t",
                projectId = "..",
            )
        }
        assertPublished<ApiError.InvalidUrl>(client()) { CatalogProductsApiService(it).get(productId = "..") }
        assertPublished<ApiError.Transport>(offline) {
            ShowcaseTransportApiService(it).uploadMultipart(body = onlyAFile)
        }
        assertPublished<ApiError.Transport>(offline) { it.apiKey() }
        assertPublished<ApiError.ApiKeyRequired>(noKey) {
            ShowcaseTransportApiService(it).uploadMultipart(body = onlyAFile)
        }
        assertPublished<ApiError.InvalidHeaderValue>(client()) {
            ShowcaseParametersApiService(it).echoValues(pathNumbers = listOf(1), count = 1, headerText = "é")
        }
        assertPublished<ApiError.Transport>(unreachable) { CatalogProductsApiService(it).get(productId = "p1") }
        assertPublished<ApiError.UnexpectedStatusCode>(client()) { CatalogProductsApiService(it).get(productId = "p1") }
        assertPublished<ApiError.UnexpectedStatusCode>(client()) {
            ShowcaseEventStreamsApiService(it).generateReport(body = ReportRequest(query = "sales")).toList()
        }
        assertPublished<ApiError.InvalidHeaderValue>(client()) {
            ShowcaseWebSocketsApiService(it).chat(roomId = "lobby", clientVersion = "é")
        }
        assertPublished<ApiError.UnexpectedStatusCode>(client()) {
            ShowcaseWebSocketsApiService(it).chat(roomId = "lobby")
        }
    }

    @Test
    fun aMissingPartIsNamed() =
        runBlocking {
            val body = MultipartBody(mapOf("file" to MultipartBody.Part.bytes(byteArrayOf(1), "a.txt")))

            val failure = failureOf { ShowcaseTransportApiService(client()).uploadMultipart(body = body) }

            assertEquals(ApiError.MissingRequiredPart("metadata"), failure)
            assertEquals(0, server.requestCount)
        }

    @Test
    fun theCauseIsTheOriginalException() =
        runBlocking {
            val offline = IOException("offline")
            val broken = IllegalStateException("broken")
            val failingHttpClient = httpClient.newBuilder().addInterceptor { throw offline }.build()
            val failingCodec =
                object : BodyCodec {
                    override suspend fun <T> decode(
                        response: ApiResponse,
                        responseType: ApiResponseType<T>,
                    ): T = throw broken
                }
            server.dispatcher =
                object : Dispatcher() {
                    override fun dispatch(request: RecordedRequest) = MockResponse().setBody("{}")
                }

            val key = failureOf { client(apiKey = { throw offline }).apiKey() }
            assertTrue("$key", key is ApiError.Transport)
            assertSame(offline, key?.cause)

            val request = failureOf { client(apiKey = { throw broken }).apiKey() }
            assertTrue("$request", request is ApiError.InvalidRequest)
            assertSame(broken, request?.cause)

            val call =
                failureOf { CatalogProductsApiService(client(httpClient = failingHttpClient)).get(productId = "p1") }
            assertTrue("$call", call is ApiError.Transport)
            assertSame(offline, call?.cause)

            val stream =
                failureOf {
                    ShowcaseEventStreamsApiService(client(httpClient = failingHttpClient))
                        .generateReport(body = ReportRequest(query = "sales"))
                        .toList()
                }
            assertTrue("$stream", stream is ApiError.Transport)
            assertSame(offline, stream?.cause)

            val decodingClient =
                RetrofitRestClient(httpClient, BaseUrlProvider { server.url("/").toString() }, bodyCodec = failingCodec)
            val decoding = failureOf { CatalogProductsApiService(decodingClient).get(productId = "p1") }
            assertTrue("$decoding", decoding is ApiError.Decoding)
            assertSame(broken, decoding?.cause)
        }

    @Test
    fun cancellationIsNotAnError() =
        runBlocking {
            val waiting = CompletableDeferred<Unit>()
            val client =
                client(apiKey = {
                    waiting.complete(Unit)
                    awaitCancellation()
                })
            val published = CopyOnWriteArrayList<ApiError>()
            val collector = launch(Dispatchers.Unconfined) { client.errors.toList(published) }

            val call = launch { client.apiKey() }
            waiting.await()
            call.cancelAndJoin()

            assertTrue(call.isCancelled)
            assertEquals(emptyList<ApiError>(), published)
            collector.cancelAndJoin()
        }

    private inline fun <reified E : ApiError> assertPublished(
        client: RestClient,
        crossinline call: suspend (RestClient) -> Unit,
    ) = runBlocking {
        val published = CopyOnWriteArrayList<ApiError>()
        val collector = launch(Dispatchers.Unconfined) { client.errors.toList(published) }

        val failure = failureOf { call(client) }

        assertTrue("Unexpected failure: $failure", failure is E)
        assertEquals(listOf(failure), published)
        collector.cancelAndJoin()
    }

    private suspend fun failureOf(call: suspend () -> Any?): Throwable? = runCatching { call() }.exceptionOrNull()

    private fun client(
        httpClient: OkHttpClient = this.httpClient,
        baseUrl: String = server.url("/").toString(),
        apiKey: suspend () -> String? = { "sample" },
    ): RestClient = createRestClient(httpClient, BaseUrlProvider { baseUrl }, ApiKeyProvider { apiKey() })
}
