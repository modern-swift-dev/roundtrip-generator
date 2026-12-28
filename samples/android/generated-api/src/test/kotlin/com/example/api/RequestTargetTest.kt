package com.example.api

import com.example.api.catalog.products.CatalogProductsApiService
import com.example.api.showcase.parameters.ShowcaseParametersApiService
import com.example.api.showcase.parameters.models.TimeEcho
import com.example.api.showcase.partialpaths.FileOperation
import com.example.api.showcase.partialpaths.ItemCancelOperation
import com.example.api.showcase.partialpaths.ItemOperation
import com.example.api.showcase.partialpaths.PriceOperation
import com.example.api.showcase.partialpaths.RangeOperation
import com.example.api.showcase.paths.BatchOperation
import com.example.api.showcase.paths.EncodedOperation
import com.example.api.showcase.paths.HyphenOperation
import com.example.api.showcase.paths.LowerOperation
import com.example.api.showcase.paths.PercentOperation
import com.example.api.showcase.paths.PlainOperation
import com.example.api.showcase.paths.PunctuationEncodedOperation
import com.example.api.showcase.paths.PunctuationOperation
import com.example.api.showcase.paths.QuotedOperation
import com.example.api.showcase.paths.ReservedOperation
import com.example.api.showcase.paths.SymbolsOperation
import com.example.api.showcase.paths.UpperOperation
import com.example.api.showcase.paths.WildcardsOperation
import com.example.api.showcase.samplemodels.ShowcaseSampleModelsApiService
import com.example.api.tenant.projecttask.TenantProjectTaskApiService
import kotlinx.coroutines.runBlocking
import kotlinx.datetime.LocalTime
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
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
import java.io.File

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
        client = client(api.url("/api/v1").toString())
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
            for (basePath in listOf("", "/", "/api/v1", "/api/v1/")) {
                val client = client(api.url("/").toString().removeSuffix("/") + basePath)
                for (next in listOf("/other/items?page=2", "items?page=2", "?page=2", "../items?page=2")) {
                    client.nextProjects(next)
                }

                val directory = if (basePath.length > 1) "/api/v1/" else "/"
                val parent = if (basePath.length > 1) "/api/" else "/"
                val requests = List(4) { api.takeRequest() }
                assertEquals(
                    listOf(
                        "/other/items?page=2",
                        "${directory}items?page=2",
                        "$directory?page=2",
                        "${parent}items?page=2",
                    ),
                    requests.map { it.path },
                )
                for (request in requests) {
                    assertEquals("tenant", request.getHeader("X-Tenant-Id"))
                    assertEquals("default", request.getHeader("X-Default"))
                }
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
                client.nextProjects(next)
                client.execute(NextPage(next, mapOf("Cookie" to "session=1")), setOf(200))
            }
            client.nextProjects(foreign.url("/next").toString().removePrefix("http:"))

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
    fun timesAlwaysHaveSeconds() =
        runBlocking {
            runCatching {
                ShowcaseParametersApiService(client).echoTimes(
                    pathTime = LocalTime(9, 0),
                    queryTime = LocalTime(10, 0),
                    headerTime = LocalTime(11, 0),
                    cookieTime = LocalTime(12, 0),
                    body = TimeEcho(days = emptyList(), times = emptyList()),
                )
            }

            val received = api.received().single()
            assertEquals("/api/v1/showcase/parameters/times/09%3A00%3A00?query_time=10%3A00%3A00", received.path)
            assertEquals("11:00:00", received.getHeader("X-Time"))
            assertEquals("cookie_time=12%3A00%3A00", received.getHeader("Cookie"))
        }

    @Test
    fun cookiesMayBeEmptyOrDots() {
        assertEquals("a=; b=.; c=..", mapOf("a" to "", "b" to ".", "c" to "..").toCookieHeader())
    }

    @Test
    fun emptyArraysAreSent() =
        runBlocking {
            runCatching {
                ShowcaseParametersApiService(client).echoValues(
                    pathNumbers = listOf(1),
                    count = 1,
                    numbers = emptyList(),
                    defaulted = emptyList(),
                    headerTexts = emptyList(),
                    cookieNumbers = emptyList(),
                )
            }

            val sent = api.received().single()
            assertEquals("/api/v1/showcase/parameters/values/1?count=1&numbers=&defaulted=", sent.path)
            assertEquals("", sent.getHeader("X-Texts"))
            assertEquals("cookie_numbers=", sent.getHeader("Cookie"))
            assertNull(sent.getHeader("X-Numbers"))
        }

    @Test
    fun headerValuesThatAreNotPrintableAsciiAreRefused() =
        runBlocking {
            for (value in listOf("é", "日本", "a\r\nX-Other: b", "\u007f")) {
                val failure =
                    runCatching {
                        ShowcaseParametersApiService(client).echoValues(
                            pathNumbers = listOf(1),
                            count = 1,
                            headerText = value,
                        )
                    }.exceptionOrNull()
                assertEquals(ApiError.InvalidHeaderValue("X-Text"), failure)
            }
            assertEquals(0, api.requestCount)
        }

    @Test
    fun everyClientSendsTheSamePaths() =
        runBlocking {
            val table = File("../../path-cases.json").readText()
            val cases = Json.parseToJsonElement(table).jsonArray.map { it.jsonObject }
            for (case in cases) {
                val values = case.getValue("values").jsonArray.map { it.jsonPrimitive.content }
                client.execute(request(case.getValue("operation").jsonPrimitive.content, values), setOf(200))
            }
            assertEquals(
                cases.map { "/api/v1" + it.getValue("target").jsonPrimitive.content },
                api.received().map { it.path },
            )
        }

    /** A row of `samples/path-cases.json`, which the tests of every generated server and client read. */
    private fun request(
        operation: String,
        values: List<String>,
    ): ApiRequestConvertible =
        when (operation) {
            "plain" -> PlainOperation.Request()
            "encoded" -> EncodedOperation.Request()
            "punctuation" -> PunctuationOperation.Request()
            "punctuationEncoded" -> PunctuationEncodedOperation.Request()
            "reserved" -> ReservedOperation.Request()
            "quoted" -> QuotedOperation.Request()
            "percent" -> PercentOperation.Request()
            "wildcards" -> WildcardsOperation.Request()
            "batch" -> BatchOperation.Request()
            "upper" -> UpperOperation.Request()
            "lower" -> LowerOperation.Request()
            "hyphen" -> HyphenOperation.Request(userId = values[0])
            "symbols" -> SymbolsOperation.Request(groupId = values[0])
            "item" -> ItemOperation.Request(id = values[0])
            "itemCancel" -> ItemCancelOperation.Request(id = values[0])
            "file" -> FileOperation.Request(name = values[0])
            "price" -> PriceOperation.Request(amount = values[0])
            "range" -> RangeOperation.Request(low = values[0], high = values[1])
            else -> error("No operation $operation")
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

    private fun client(baseUrl: String) =
        createRestClient(
            httpClient = httpClient,
            baseUrlProvider = BaseUrlProvider { baseUrl },
            apiKeyProvider = ApiKeyProvider { "Bearer test" },
            defaultHttpHeaderProvider = DefaultHttpHeaderProvider { mapOf("X-Default" to "default") },
        )

    private suspend fun RestClient.nextProjects(next: String) =
        TenantProjectTaskApiService(this).getNextPageForListOperation(
            currentPage = PagedResults(results = emptyList(), next = next),
            tenantId = "tenant",
            projectId = "p1",
        )

    private fun MockWebServer.received(): List<RecordedRequest> = List(requestCount) { takeRequest() }
}
