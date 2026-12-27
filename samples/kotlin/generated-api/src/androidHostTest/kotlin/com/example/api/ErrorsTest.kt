package com.example.api

import com.example.api.catalog.products.CatalogProductsApiService
import com.example.api.catalog.products.GetOperation
import com.example.api.showcase.eventstreams.GenerateReportOperation
import com.example.api.showcase.eventstreams.ShowcaseEventStreamsApiService
import com.example.api.showcase.eventstreams.models.ReportRequest
import com.example.api.showcase.parameters.EchoValuesOperation
import com.example.api.showcase.parameters.ShowcaseParametersApiService
import com.example.api.showcase.transport.ShowcaseTransportApiService
import com.example.api.showcase.transport.UploadMultipartOperation
import com.example.api.showcase.websockets.ChatOperation
import com.example.api.showcase.websockets.ShowcaseWebSocketsApiService
import com.example.api.tenant.projecttask.ListOperation
import com.example.api.tenant.projecttask.TenantProjectTaskApiService
import com.example.api.tenant.projecttask.models.IdentifiedTask
import io.ktor.client.HttpClient
import io.ktor.client.engine.okhttp.OkHttp
import io.ktor.http.HttpStatusCode
import io.ktor.server.application.ApplicationCallPipeline
import io.ktor.server.application.call
import io.ktor.server.cio.CIO
import io.ktor.server.engine.embeddedServer
import io.ktor.server.response.respond
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.CoroutineStart
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.awaitCancellation
import kotlinx.coroutines.cancelAndJoin
import kotlinx.coroutines.coroutineScope
import kotlinx.coroutines.flow.toList
import kotlinx.coroutines.launch
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.withTimeout
import java.util.concurrent.CopyOnWriteArrayList
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertTrue
import kotlin.time.Duration.Companion.seconds

/** Every [ApiError] a call throws is published once on the client's [RestClient.errors]. */
class ErrorsTest {
    @Test
    fun aCollectorThatNeverReturnsDelaysNoCall() =
        withServer {
            val client = client()
            val stuck = launch(start = CoroutineStart.UNDISPATCHED) { client.errors.collect { awaitCancellation() } }

            withTimeout(30.seconds) {
                repeat(200) {
                    assertFailsWith<ApiError.UnexpectedStatusCode> { CatalogProductsApiService(client).get(GetOperation.Request(productId = "p1")) }
                }
            }

            stuck.cancelAndJoin()
        }

    @Test
    fun eachApiErrorIsPublishedOnce() =
        withServer {
            val lastPage = PagedResults<IdentifiedTask>(results = emptyList(), next = null)
            val onlyAFile = UploadMultipartOperation.Request().withFile(MultipartBody.Part.bytes(byteArrayOf(1), "a.txt"))
            val report = GenerateReportOperation.Request(body = ReportRequest(query = "sales"))

            assertPublished<ApiError.MissingRequiredPart>(client()) { ShowcaseTransportApiService(it).uploadMultipart(onlyAFile) }
            assertPublished<ApiError.InvalidUrl>(client()) {
                TenantProjectTaskApiService(it).getNextPage(lastPage, ListOperation.Request(tenantId = "t", projectId = "p"))
            }
            assertPublished<ApiError.InvalidUrl>(client()) {
                TenantProjectTaskApiService(it).getNextPage(lastPage.copy(next = "?page=2"), ListOperation.Request(tenantId = "t", projectId = ".."))
            }
            assertPublished<ApiError.InvalidUrl>(client()) { CatalogProductsApiService(it).get(GetOperation.Request(productId = "..")) }
            assertPublished<ApiError.ApiKeyRequired>(client(apiKey = { null })) { ShowcaseTransportApiService(it).uploadMultipart(onlyAFile) }
            assertPublished<ApiError.InvalidHeaderValue>(client()) {
                ShowcaseParametersApiService(it).echoValues(EchoValuesOperation.Request(pathNumbers = listOf(1), count = 1, headerText = "é"))
            }
            assertPublished<ApiError.UnexpectedStatusCode>(client()) { CatalogProductsApiService(it).get(GetOperation.Request(productId = "p1")) }
            assertPublished<ApiError.InvalidHeaderValue>(client(defaultHeaders = mapOf("X-Default" to "é"))) {
                ShowcaseEventStreamsApiService(it).generateReport(report).toList()
            }
            assertPublished<ApiError.UnexpectedStatusCode>(client()) { ShowcaseEventStreamsApiService(it).generateReport(report).toList() }
            assertPublished<ApiError.InvalidUrl>(client()) { ShowcaseWebSocketsApiService(it).chat(ChatOperation.Request(roomId = "..")) }
            assertPublished<ApiError.InvalidHeaderValue>(client()) {
                ShowcaseWebSocketsApiService(it).chat(ChatOperation.Request(roomId = "lobby", clientVersion = "é"))
            }
            assertPublished<ApiError.UnexpectedStatusCode>(client()) { ShowcaseWebSocketsApiService(it).chat(ChatOperation.Request(roomId = "lobby")) }
        }

    @Test
    fun cancellationIsNotAnError() =
        withServer {
            val waiting = CompletableDeferred<Unit>()
            val waitingClient =
                client(apiKey = {
                    waiting.complete(Unit)
                    awaitCancellation()
                })
            val published = CopyOnWriteArrayList<ApiError>()
            val collector = launch(Dispatchers.Unconfined) { waitingClient.errors.toList(published) }

            val call = launch { waitingClient.requireApiKey() }
            waiting.await()
            call.cancelAndJoin()

            assertTrue(call.isCancelled)
            assertEquals(emptyList<ApiError>(), published)
            collector.cancelAndJoin()
        }

    private suspend inline fun <reified E : ApiError> assertPublished(
        client: RestClient,
        crossinline call: suspend (RestClient) -> Unit,
    ) = coroutineScope {
        val published = CopyOnWriteArrayList<ApiError>()
        val collector = launch(Dispatchers.Unconfined) { client.errors.toList(published) }

        val failure = assertFailsWith<E> { call(client) }

        assertEquals(listOf<ApiError>(failure), published)
        collector.cancelAndJoin()
    }

    private class Server(
        scope: CoroutineScope,
        private val httpClient: HttpClient,
        private val url: String,
    ) : CoroutineScope by scope {
        fun client(
            defaultHeaders: Map<String, String> = emptyMap(),
            apiKey: suspend () -> String? = { "sample" },
        ): RestClient =
            KtorRestClient(
                httpClient,
                baseUrlProvider = { url },
                apiKeyProvider = { apiKey() },
                defaultHttpHeaderProvider = { defaultHeaders },
            )
    }

    /** Runs [block] against a server that answers every request with `401`, the status Ktor also reports for a refused handshake. */
    private fun withServer(block: suspend Server.() -> Unit) =
        runBlocking {
            val server =
                embeddedServer(CIO, port = 0) {
                    intercept(ApplicationCallPipeline.Call) {
                        call.respond(HttpStatusCode.Unauthorized, "")
                        finish()
                    }
                }.startSuspend(wait = false)
            val httpClient = HttpClient(OkHttp)
            try {
                val port =
                    server.engine
                        .resolvedConnectors()
                        .first()
                        .port
                Server(this, httpClient, "http://127.0.0.1:$port").block()
            } finally {
                httpClient.close()
                server.stopSuspend(gracePeriodMillis = 0, timeoutMillis = 1_000)
            }
        }
}
