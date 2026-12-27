package com.example.api

import com.example.api.catalog.products.CatalogProductsApiService
import com.example.api.showcase.samplemodels.ShowcaseSampleModelsApiService
import com.example.api.tenant.projecttask.TenantProjectTaskApiService
import kotlinx.coroutines.runBlocking
import okhttp3.OkHttpClient
import okhttp3.mockwebserver.Dispatcher
import okhttp3.mockwebserver.MockResponse
import okhttp3.mockwebserver.MockWebServer
import okhttp3.mockwebserver.RecordedRequest
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertSame
import org.junit.Before
import org.junit.Test

/** Requests and their credentials reach only the endpoint an operation declares. */
class RequestTargetTest {
    private val api = MockWebServer()
    private val foreign = MockWebServer()
    private val httpClient = OkHttpClient()
    private lateinit var client: RestClient

    @Before
    fun setUp() {
        for (server in listOf(api, foreign)) {
            server.dispatcher =
                object : Dispatcher() {
                    override fun dispatch(request: RecordedRequest) = MockResponse().setBody("""{"results":[]}""")
                }
            server.start()
        }
        client =
            createRestClient(
                httpClient = httpClient,
                baseUrlProvider = BaseUrlProvider { api.url("/api/v1").toString() },
                apiKeyProvider = ApiKeyProvider { "Bearer test" },
                defaultHttpHeaderProvider = DefaultHttpHeaderProvider { mapOf("X-Default" to "default") },
            )
    }

    @After
    fun tearDown() {
        api.shutdown()
        foreign.shutdown()
        httpClient.dispatcher.executorService.shutdown()
        httpClient.connectionPool.evictAll()
    }

    @Test
    fun relativeNextIsResolvedAgainstTheBaseUrl() =
        runBlocking {
            for (next in listOf(
                "/api/v1/items?page=2",
                "items?page=2",
                "?page=2",
                api.url("/other?page=2").toString(),
            )) {
                nextProjects(next)
            }

            val requests = api.received()
            assertEquals(
                listOf("/api/v1/items?page=2", "/api/v1/items?page=2", "/api/v1/?page=2", "/other?page=2"),
                requests.map { it.path },
            )
            for (request in requests) {
                assertEquals("tenant", request.getHeader("X-Tenant-Id"))
                assertEquals("default", request.getHeader("X-Default"))
            }
            assertEquals(0, foreign.requestCount)
        }

    @Test
    fun credentialsFollowNextOnTheSameOriginOnly() =
        runBlocking {
            for (server in listOf(api, foreign)) {
                val next = server.url("/next").toString()
                ShowcaseSampleModelsApiService(client).getNextPageForFollowRuntimeUrlOperation(
                    currentPage = PagedResults(results = emptyList(), next = next),
                    requestUrl = api.url("/").toString(),
                )
                nextProjects(next)
                client.execute(NextPage(next, mapOf("Cookie" to "session=1")), setOf(200))
            }
            nextProjects(foreign.url("/next").toString().removePrefix("http:"))

            val sameOrigin = api.received()
            assertEquals(listOf("Bearer test", null, null), sameOrigin.map { it.getHeader("Authorization") })
            assertEquals(listOf(null, "tenant", null), sameOrigin.map { it.getHeader("X-Tenant-Id") })
            assertEquals(listOf(null, null, "session=1"), sameOrigin.map { it.getHeader("Cookie") })
            val received = foreign.received()
            assertEquals(4, received.size)
            for (request in received) {
                assertEquals("/next", request.path)
                assertEquals("application/json", request.getHeader("Accept"))
                for (name in listOf(
                    "Authorization",
                    "Cookie",
                    "X-Tenant-Id",
                    "X-Default",
                )) {
                    assertNull(name, request.getHeader(name))
                }
            }
        }

    @Test
    fun pathValuesThatChangeTheEndpointAreRefused() =
        runBlocking {
            for (value in listOf("..", ".", "")) {
                val failure = runCatching { CatalogProductsApiService(client).get(productId = value) }.exceptionOrNull()
                assertSame(ApiError.InvalidUrl, failure)
            }
            assertEquals(0, api.requestCount)

            for (value in listOf("...", ".a", "%2e%2e", "../x")) {
                runCatching { CatalogProductsApiService(client).get(productId = value) }
            }
            assertEquals(
                listOf("...", ".a", "%252e%252e", "..%2Fx").map { "/api/v1/api/v2/products/$it" },
                api.received().map { it.path },
            )
        }

    @Test
    fun cookiesMayBeEmptyOrDots() {
        assertEquals("a=; b=.; c=..", mapOf("a" to "", "b" to ".", "c" to "..").toCookieHeader())
    }

    private class NextPage(
        val next: String,
        val headers: Map<String, String>,
    ) : ApiRequestConvertible {
        override fun toApiRequest() =
            ApiRequest(
                method = "GET",
                path = ApiRequestPath.NextPage(next),
                headers = headers,
                accept = "application/json",
            )
    }

    private suspend fun nextProjects(next: String) =
        TenantProjectTaskApiService(client).getNextPageForListOperation(
            currentPage = PagedResults(results = emptyList(), next = next),
            tenantId = "tenant",
            projectId = "p1",
        )

    private fun MockWebServer.received(): List<RecordedRequest> = List(requestCount) { takeRequest() }
}
