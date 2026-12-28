package com.example.api

import com.example.api.catalog.products.CatalogProductsApiService
import com.example.api.catalog.products.GetOperation
import com.example.api.showcase.eventstreams.ShowcaseEventStreamsApiService
import com.example.api.showcase.eventstreams.WatchNotificationsOperation
import com.example.api.showcase.parameters.EchoTimesOperation
import com.example.api.showcase.parameters.EchoValuesOperation
import com.example.api.showcase.parameters.ShowcaseParametersApiService
import com.example.api.showcase.parameters.models.TimeEcho
import com.example.api.showcase.partialpaths.ItemCancelOperation
import com.example.api.showcase.partialpaths.FileOperation
import com.example.api.showcase.partialpaths.ItemOperation
import com.example.api.showcase.partialpaths.PriceOperation
import com.example.api.showcase.partialpaths.RangeOperation
import com.example.api.showcase.paths.BatchOperation
import com.example.api.showcase.paths.EncodedOperation
import com.example.api.showcase.paths.PunctuationEncodedOperation
import com.example.api.showcase.paths.HyphenOperation
import com.example.api.showcase.paths.LowerOperation
import com.example.api.showcase.paths.PercentOperation
import com.example.api.showcase.paths.PlainOperation
import com.example.api.showcase.paths.PunctuationOperation
import com.example.api.showcase.paths.QuotedOperation
import com.example.api.showcase.paths.ReservedOperation
import com.example.api.showcase.paths.SymbolsOperation
import com.example.api.showcase.paths.UpperOperation
import com.example.api.showcase.paths.WildcardsOperation
import com.example.api.showcase.samplemodels.FollowRuntimeUrlOperation
import com.example.api.showcase.samplemodels.ShowcaseSampleModelsApiService
import com.example.api.showcase.samplemodels.models.PrimitiveMatrix
import com.example.api.showcase.transport.ShowcaseTransportApiService
import com.example.api.showcase.transport.UploadImageOperation
import com.example.api.showcase.websockets.ChatOperation
import com.example.api.showcase.websockets.ShowcaseWebSocketsApiService
import com.example.api.tenant.projecttask.ListOperation
import com.example.api.tenant.projecttask.TenantProjectTaskApiService
import io.ktor.client.HttpClient
import io.ktor.client.engine.okhttp.OkHttp
import io.ktor.client.plugins.contentnegotiation.ContentNegotiation
import io.ktor.http.ContentType
import io.ktor.serialization.kotlinx.json.json
import io.ktor.server.application.ApplicationCallPipeline
import io.ktor.server.application.call
import io.ktor.server.cio.CIO
import io.ktor.server.engine.embeddedServer
import io.ktor.server.request.uri
import io.ktor.server.response.respondText
import io.ktor.util.toMap
import kotlinx.coroutines.flow.collect
import kotlinx.coroutines.runBlocking
import kotlinx.datetime.LocalTime
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import java.io.File
import java.util.concurrent.CopyOnWriteArrayList
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertNull
import kotlin.test.assertTrue

/** Requests and their credentials reach only the endpoint an operation declares. */
class RequestTargetTest {
    private class Received(
        val uri: String,
        private val headers: Map<String, List<String>>,
    ) {
        fun header(name: String): String? {
            val values = headers.filterKeys { it.equals(name, ignoreCase = true) }.values.flatten()
            assertTrue(values.size <= 1, "$name was sent more than once: $values")
            return values.firstOrNull()
        }
    }

    private class Server(
        val url: String,
        val requests: List<Received>,
    )

    @Test
    fun relativeNextIsResolvedAgainstTheBaseUrl() {
        for (basePath in listOf("", "/", "/api/v1", "/api/v1/")) {
            withServers(basePath) { client, api, foreign ->
                for (next in listOf("/other/items?page=2", "items?page=2", "?page=2", "../items?page=2")) {
                    client.nextProjects(next)
                }

                val directory = if (basePath.length > 1) "/api/v1/" else "/"
                val parent = if (basePath.length > 1) "/api/" else "/"
                assertEquals(
                    listOf("/other/items?page=2", "${directory}items?page=2", "$directory?page=2", "${parent}items?page=2"),
                    api.requests.map { it.uri },
                )
                for (request in api.requests) {
                    assertEquals("tenant", request.header("X-Tenant-Id"))
                    assertEquals("default", request.header("X-Default"))
                }
                assertEquals(0, foreign.requests.size)
            }
        }
    }

    @Test
    fun credentialsFollowNextOnTheSameOriginOnly() =
        withServers { client, api, foreign ->
            for (server in listOf(api, foreign)) {
                val page = PagedResults<PrimitiveMatrix>(results = emptyList(), next = "${server.url}/next")
                ShowcaseSampleModelsApiService(client).getNextPage(page, FollowRuntimeUrlOperation.Request(requestUrl = api.url))
                client.nextProjects("${server.url}/next")
                client.execute(NextPage("${server.url}/next", mapOf("Cookie" to "session=1")), setOf(200))
            }
            client.nextProjects(foreign.url.replace("http:", "") + "/next")

            assertEquals(listOf("Bearer test", null, null), api.requests.map { it.header("Authorization") })
            assertEquals(listOf(null, "tenant", null), api.requests.map { it.header("X-Tenant-Id") })
            assertEquals(listOf(null, null, "session=1"), api.requests.map { it.header("Cookie") })
            assertEquals(4, foreign.requests.size)
            for (request in foreign.requests) {
                assertEquals("/next", request.uri)
                assertEquals("application/json", request.header("Accept"))
                for (name in listOf("Authorization", "Cookie", "X-Tenant-Id", "X-Default")) assertNull(request.header(name), name)
            }
        }

    @Test
    fun pathValuesThatChangeTheEndpointAreRefused() =
        withServers { client, api, _ ->
            for (value in listOf("..", ".", "")) {
                assertFailsWith<ApiError.InvalidUrl> { CatalogProductsApiService(client).get(GetOperation.Request(productId = value)) }
            }
            assertEquals(0, api.requests.size)

            for (value in listOf("...", ".a", "%2e%2e", "../x")) {
                runCatching { CatalogProductsApiService(client).get(GetOperation.Request(productId = value)) }
            }
            assertEquals(
                listOf("...", ".a", "%252e%252e", "..%2Fx").map { "/api/v1/api/v2/products/$it" },
                api.requests.map { it.uri },
            )
        }

    @Test
    fun timesAlwaysHaveSeconds() =
        withServers { client, api, _ ->
            val request =
                EchoTimesOperation.Request(
                    pathTime = LocalTime(9, 0),
                    queryTime = LocalTime(10, 0),
                    headerTime = LocalTime(11, 0),
                    cookieTime = LocalTime(12, 0),
                    body = TimeEcho(days = emptyList(), times = emptyList()),
                )
            runCatching { ShowcaseParametersApiService(client).echoTimes(request) }

            val received = api.requests.single()
            assertEquals("/api/v1/showcase/parameters/times/09%3A00%3A00?query_time=10%3A00%3A00", received.uri)
            assertEquals("11:00:00", received.header("X-Time"))
            assertEquals("cookie_time=12%3A00%3A00", received.header("Cookie"))
        }

    @Test
    fun wildcardUploadSendsTheTypeOfTheRequest() =
        withServers { client, api, _ ->
            runCatching { ShowcaseTransportApiService(client).uploadImage(UploadImageOperation.Request(contentType = "image/png", body = byteArrayOf(1))) }

            assertEquals("image/png", api.requests.single().header("Content-Type"))
        }

    @Test
    fun cookiesMayBeEmptyOrDots() {
        assertEquals("a=; b=.; c=..", mapOf("a" to "", "b" to ".", "c" to "..").toCookieHeader())
    }

    @Test
    fun emptyArraysAreSent() =
        withServers { client, api, _ ->
            val request =
                EchoValuesOperation.Request(
                    pathNumbers = listOf(1),
                    count = 1,
                    whole = 5_000_000_000,
                    numbers = emptyList(),
                    defaulted = emptyList(),
                    headerTexts = emptyList(),
                    cookieNumbers = emptyList(),
                )
            runCatching { ShowcaseParametersApiService(client).echoValues(request) }

            val sent = api.requests.single()
            assertEquals("/api/v1/showcase/parameters/values/1?count=1&whole=5000000000&numbers=&defaulted=", sent.uri)
            assertEquals("", sent.header("X-Texts"))
            assertEquals("cookie_numbers=", sent.header("Cookie"))
            assertNull(sent.header("X-Numbers"))
        }

    @Test
    fun headerValuesThatAreNotPrintableAsciiAreRefused() =
        withServers { client, api, _ ->
            for (value in listOf("é", "日本", "a\r\nX-Other: b", "\u007f")) {
                val request = EchoValuesOperation.Request(pathNumbers = listOf(1), count = 1, headerText = value)
                val error = assertFailsWith<ApiError.InvalidHeaderValue> { ShowcaseParametersApiService(client).echoValues(request) }
                assertEquals("X-Text", error.name)
            }
            assertEquals(0, api.requests.size)
        }

    @Test
    fun requestHeadersReplaceDefaultOnesWhateverTheCase() =
        withServers(
            defaultHeaders =
                mapOf(
                    "authorization" to "default",
                    "content-type" to "text/default",
                    "last-event-id" to "default",
                    "x-client-version" to "default",
                    "X-Default" to "default",
                ),
        ) { client, api, _ ->
            runCatching { ShowcaseTransportApiService(client).uploadImage(UploadImageOperation.Request(contentType = "image/png", body = byteArrayOf(1))) }
            runCatching { ShowcaseEventStreamsApiService(client).watchNotifications(WatchNotificationsOperation.Request(lastEventId = "7")).collect() }
            runCatching { ShowcaseWebSocketsApiService(client).chat(ChatOperation.Request(roomId = "lobby", clientVersion = "2.1.0")) }

            val (operation, eventStream, messageChannel) = api.requests
            assertEquals("image/png", operation.header("Content-Type"))
            assertEquals("7", eventStream.header("Last-Event-ID"))
            assertEquals("2.1.0", messageChannel.header("X-Client-Version"))
            assertEquals(listOf("Bearer test", "default", "Bearer test"), api.requests.map { it.header("Authorization") })
            assertEquals(listOf("default", "default", "default"), api.requests.map { it.header("X-Default") })
        }

    @Test
    fun everyClientSendsTheSamePaths() =
        withServers { client, api, _ ->
            val table = File("../../path-cases.json").readText()
            val cases = Json.parseToJsonElement(table).jsonArray.map { it.jsonObject }
            for (case in cases) {
                val values = case.getValue("values").jsonArray.map { it.jsonPrimitive.content }
                client.execute(request(case.getValue("operation").jsonPrimitive.content, values), setOf(200))
            }
            assertEquals(
                cases.map { "/api/v1" + it.getValue("target").jsonPrimitive.content },
                api.requests.map { it.uri },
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
        override fun toApiRequest() = ApiRequest(method = "GET", path = ApiRequestPath.NextPage(next), headers = headers, accept = "application/json")
    }

    private suspend fun RestClient.nextProjects(next: String) =
        TenantProjectTaskApiService(this).getNextPage(
            PagedResults(results = emptyList(), next = next),
            ListOperation.Request(tenantId = "tenant", projectId = "p1"),
        )

    private fun withServers(
        basePath: String = "/api/v1",
        defaultHeaders: Map<String, String> = mapOf("X-Default" to "default"),
        block: suspend (client: KtorRestClient, api: Server, foreign: Server) -> Unit,
    ) = runBlocking {
            withServer { api ->
                withServer { foreign ->
                    val httpClient = HttpClient(OkHttp) { install(ContentNegotiation) { json() } }
                    try {
                        val client =
                            KtorRestClient(
                                httpClient = httpClient,
                                baseUrlProvider = { api.url + basePath },
                                apiKeyProvider = { "Bearer test" },
                                defaultHttpHeaderProvider = { defaultHeaders },
                            )
                        block(client, api, foreign)
                    } finally {
                        httpClient.close()
                    }
                }
            }
        }

    private suspend fun withServer(block: suspend (Server) -> Unit) {
        val requests = CopyOnWriteArrayList<Received>()
        val server =
            embeddedServer(CIO, port = 0) {
                intercept(ApplicationCallPipeline.Call) {
                    // Copied because the server reuses the memory of the headers after the call.
                    requests.add(Received(call.request.uri, call.request.headers.toMap()))
                    call.respondText("""{"results":[]}""", ContentType.Application.Json)
                    finish()
                }
            }.startSuspend(wait = false)
        try {
            val port =
                server.engine
                    .resolvedConnectors()
                    .first()
                    .port
            block(Server("http://127.0.0.1:$port", requests))
        } finally {
            server.stopSuspend(gracePeriodMillis = 0, timeoutMillis = 1_000)
        }
    }
}
