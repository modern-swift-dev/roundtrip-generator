package com.example.wire

import com.example.api.KtorRestClient
import com.example.api.showcase.parameters.EchoNamesOperation
import com.example.api.showcase.parameters.ShowcaseParametersApiService
import com.example.wire.wire.parameters.ValuesInCookieOperation
import com.example.wire.wire.parameters.ValuesInHeaderOperation
import com.example.wire.wire.parameters.ValuesInOptionalCookieOperation
import com.example.wire.wire.parameters.ValuesInOptionalHeaderOperation
import com.example.wire.wire.parameters.ValuesInOptionalQueryOperation
import com.example.wire.wire.parameters.ValuesInPathOperation
import com.example.wire.wire.parameters.ValuesInQueryOperation
import com.example.wire.wire.parameters.WireParametersApiService
import io.ktor.client.HttpClient
import io.ktor.client.engine.okhttp.OkHttp
import io.ktor.http.ContentType
import io.ktor.server.cio.CIO
import io.ktor.server.engine.embeddedServer
import io.ktor.server.request.uri
import io.ktor.server.response.respondText
import io.ktor.server.routing.get
import io.ktor.server.routing.routing
import io.ktor.util.toMap
import kotlinx.coroutines.flow.toList
import kotlinx.coroutines.runBlocking
import java.util.concurrent.CopyOnWriteArrayList
import kotlin.test.Test
import kotlin.test.assertEquals

/** Parameters named like the members and local variables of the generated code are sent like any other. */
class ParametersTest {
    @Test
    fun everyLocationSendsTheCallersValues() {
        val requests = CopyOnWriteArrayList<Pair<String, Map<String, String>>>()
        withClient(requests) { client ->
            val service = WireParametersApiService(client)
            service.valuesInPath(ValuesInPathOperation.Request(values = "a/b", cookies = "c;d"))
            service.valuesInQuery(ValuesInQueryOperation.Request(values = "a/b", cookies = listOf("c", "d")))
            service.valuesInOptionalQuery(ValuesInOptionalQueryOperation.Request(values = listOf("a", "b"), cookies = "c;d"))
            service.valuesInHeader(ValuesInHeaderOperation.Request(values = "a/b", cookies = "c;d"))
            service.valuesInOptionalHeader(ValuesInOptionalHeaderOperation.Request(values = "a/b", cookies = "c;d"))
            service.valuesInCookie(ValuesInCookieOperation.Request(values = "a/b", cookies = "c;d"))
            service.valuesInOptionalCookie(ValuesInOptionalCookieOperation.Request(values = "a/b", cookies = "c;d"))
        }

        val expected =
            listOf(
                "/wire/parameters/values_in_path/a%2Fb?cookies=c%3Bd" to emptyMap(),
                "/wire/parameters/values_in_query?values=a%2Fb&cookies=c%2Cd" to emptyMap(),
                "/wire/parameters/values_in_optional_query?values=a%2Cb" to mapOf("X-cookies" to "c;d"),
                "/wire/parameters/values_in_header" to mapOf("X-values" to "a/b", "X-cookies" to "c;d"),
                "/wire/parameters/values_in_optional_header" to mapOf("X-values" to "a/b", "Cookie" to "cookies=c%3Bd"),
                "/wire/parameters/values_in_cookie" to mapOf("Cookie" to "cookies=c%3Bd; values=a%2Fb"),
                "/wire/parameters/values_in_optional_cookie/c%3Bd" to mapOf("Cookie" to "values=a%2Fb"),
            )
        assertEquals(
            expected,
            requests.map { (uri, headers) ->
                uri to listOf("X-values", "X-cookies", "Cookie").mapNotNull { name -> headers[name]?.let { name to it } }.toMap()
            },
        )
    }

    @Test
    fun aStreamSendsTheCallersValues() {
        val requests = CopyOnWriteArrayList<Pair<String, Map<String, String>>>()
        withClient(requests) { client ->
            val events =
                ShowcaseParametersApiService(client).echoNames(
                    EchoNamesOperation.Request(
                        service = "service",
                        values = listOf("values"),
                        security = "security",
                        request = "request",
                        eventStreams = "eventStreams",
                        client = "client",
                        cookies = "cookies",
                        headers = "headers",
                    ),
                )
            assertEquals(listOf<EchoNamesOperation.Event>(EchoNamesOperation.Event.Names(listOf("a"))), events.toList())
        }

        val (uri, headers) = requests.single()
        assertEquals("/showcase/parameters/names/service?values=values&security=security&request=request", uri)
        assertEquals("eventStreams", headers["X-Event-Streams"])
        assertEquals("client", headers["X-Client"])
        assertEquals("cookies=cookies; headers=headers", headers["Cookie"])
        assertEquals("key", headers["Authorization"])
    }

    private fun withClient(
        requests: MutableList<Pair<String, Map<String, String>>>,
        body: suspend (KtorRestClient) -> Unit,
    ) = runBlocking {
        val server =
            embeddedServer(CIO, port = 0) {
                routing {
                    get("/showcase/{path...}") {
                        requests += call.request.uri to call.request.headers.toMap().mapValues { it.value.single() }
                        call.respondText("event: names\ndata: [\"a\"]\n\n", ContentType.Text.EventStream)
                    }
                    get("/wire/{path...}") {
                        requests += call.request.uri to call.request.headers.toMap().mapValues { it.value.single() }
                        call.respondText("\"\"", ContentType.Application.Json)
                    }
                }
            }.start()
        val httpClient = HttpClient(OkHttp)
        try {
            val port = server.engine.resolvedConnectors().first().port
            body(KtorRestClient(httpClient = httpClient, baseUrlProvider = { "http://127.0.0.1:$port" }, apiKeyProvider = { "key" }))
        } finally {
            httpClient.close()
            server.stop(gracePeriodMillis = 0, timeoutMillis = 0)
        }
    }
}
