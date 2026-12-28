package com.example.wire

import com.example.api.ApiKeyProvider
import com.example.api.BaseUrlProvider
import com.example.api.createRestClient
import com.example.api.showcase.parameters.EchoNamesOperation
import com.example.api.showcase.parameters.ShowcaseParametersApiService
import com.example.wire.wire.parameters.WireParametersApiService
import kotlinx.coroutines.flow.toList
import kotlinx.coroutines.runBlocking
import okhttp3.OkHttpClient
import okhttp3.mockwebserver.MockResponse
import okhttp3.mockwebserver.MockWebServer
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Before
import org.junit.Test

/** Parameters named like the members and local variables of the generated code are sent like any other. */
class ParametersTest {
    private val server = MockWebServer()
    private val httpClient = OkHttpClient()
    private val client =
        createRestClient(
            httpClient = httpClient,
            baseUrlProvider = BaseUrlProvider { server.url("/").toString() },
            apiKeyProvider = ApiKeyProvider { "key" },
        )

    @Before
    fun setUp() {
        server.start()
    }

    @After
    fun tearDown() {
        server.shutdown()
        httpClient.dispatcher.executorService.shutdown()
        httpClient.connectionPool.evictAll()
    }

    @Test
    fun everyLocationSendsTheCallersValues() =
        runBlocking {
            val service = WireParametersApiService(client)
            repeat(7) { server.enqueue(MockResponse().setHeader("Content-Type", "application/json").setBody("\"\"")) }
            with(service) {
                valuesInPath(values = "a/b", cookies = "c;d")
                valuesInQuery(values = "a/b", cookies = listOf("c", "d"))
                valuesInOptionalQuery(values = listOf("a", "b"), cookies = "c;d")
                valuesInHeader(values = "a/b", cookies = "c;d")
                valuesInOptionalHeader(values = "a/b", cookies = "c;d")
                valuesInCookie(values = "a/b", cookies = "c;d")
                valuesInOptionalCookie(values = "a/b", cookies = "c;d")
            }

            val expected =
                listOf(
                    "/wire/parameters/values_in_path/a%2Fb?cookies=c%3Bd" to emptyMap(),
                    "/wire/parameters/values_in_query?values=a%2Fb&cookies=c%2Cd" to emptyMap(),
                    "/wire/parameters/values_in_optional_query?values=a%2Cb" to mapOf("X-cookies" to "c;d"),
                    "/wire/parameters/values_in_header" to mapOf("X-values" to "a/b", "X-cookies" to "c;d"),
                    "/wire/parameters/values_in_optional_header" to
                        mapOf("X-values" to "a/b", "Cookie" to "cookies=c%3Bd"),
                    "/wire/parameters/values_in_cookie" to mapOf("Cookie" to "cookies=c%3Bd; values=a%2Fb"),
                    "/wire/parameters/values_in_optional_cookie/c%3Bd" to mapOf("Cookie" to "values=a%2Fb"),
                )
            for ((path, headers) in expected) {
                val request = server.takeRequest()
                assertEquals(path, request.path)
                val sent =
                    listOf("X-values", "X-cookies", "Cookie").mapNotNull { name ->
                        request.getHeader(name)?.let {
                            name to
                                it
                        }
                    }
                assertEquals(path, headers, sent.toMap())
            }
        }

    @Test
    fun aStreamSendsTheCallersValues() =
        runBlocking {
            server.enqueue(
                MockResponse()
                    .setHeader("Content-Type", "text/event-stream")
                    .setBody("event: names\ndata: [\"a\"]\n\n"),
            )
            val events =
                ShowcaseParametersApiService(client).echoNames(
                    service = "service",
                    values = listOf("values"),
                    security = "security",
                    request = "request",
                    eventStreams = "eventStreams",
                    client = "client",
                    cookies = "cookies",
                    headers = "headers",
                )

            assertEquals(listOf(EchoNamesOperation.Event.Names(listOf("a"))), events.toList())
            val request = server.takeRequest()
            assertEquals(
                "/showcase/parameters/names/service?values=values&security=security&request=request",
                request.path,
            )
            assertEquals("eventStreams", request.getHeader("X-Event-Streams"))
            assertEquals("client", request.getHeader("X-Client"))
            assertEquals("cookies=cookies; headers=headers", request.getHeader("Cookie"))
            assertEquals("key", request.getHeader("Authorization"))
        }
}
