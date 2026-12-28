package com.example.api

import com.example.api.showcase.eventstreams.GenerateReportOperation
import com.example.api.showcase.eventstreams.ShowcaseEventStreamsApiService
import com.example.api.showcase.eventstreams.models.ReportRequest
import com.example.api.showcase.websockets.ChatOperation
import com.example.api.showcase.websockets.ShowcaseWebSocketsApiService
import io.ktor.client.HttpClient
import io.ktor.client.engine.okhttp.OkHttp
import io.ktor.client.plugins.HttpRedirect
import io.ktor.client.plugins.HttpRequestRetry
import io.ktor.client.plugins.HttpSend
import io.ktor.client.plugins.SendCountExceedException
import io.ktor.client.plugins.cookies.CookiesStorage
import io.ktor.client.plugins.cookies.HttpCookies
import io.ktor.client.plugins.plugin
import io.ktor.http.ContentType
import io.ktor.http.Cookie
import io.ktor.http.HttpHeaders
import io.ktor.http.HttpStatusCode
import io.ktor.http.Url
import io.ktor.server.application.ApplicationCallPipeline
import io.ktor.server.application.call
import io.ktor.server.cio.CIO
import io.ktor.server.engine.embeddedServer
import io.ktor.server.request.httpMethod
import io.ktor.server.request.path
import io.ktor.server.request.receiveText
import io.ktor.server.response.header
import io.ktor.server.response.respondText
import io.ktor.util.toMap
import kotlinx.coroutines.flow.toList
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.withTimeout
import java.net.ProtocolException
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.CopyOnWriteArrayList
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertNull
import kotlin.time.Duration.Companion.seconds

/** A redirect to another origin, such as another port, does not carry the app's headers. */
class RedirectTest {
    private class Received(
        val method: String,
        val path: String,
        val headers: Map<String, List<String>>,
        val body: String,
    ) {
        fun header(name: String): String? = headers.entries.firstOrNull { it.key.equals(name, ignoreCase = true) }?.value?.single()

        fun assertCredentials(sent: Boolean) {
            for ((name, value) in CREDENTIALS + ("X-Default" to "default")) assertEquals(value.takeIf { sent }, header(name), name)
        }
    }

    private class Server(
        val url: String,
        /** Redirects by path. Every other request succeeds. */
        val redirects: MutableMap<String, Pair<Int, String>>,
        val requests: MutableList<Received>,
    )

    @Test
    fun aRedirectToAnotherOriginDropsTheHeadersOfTheApp() =
        withServers { api, foreign ->
            for (status in listOf(301, 302, 303, 307, 308)) {
                api.redirects["/start"] = status to "${foreign.url}/end"
                client(api).execute(request("GET"), setOf(200))

                api.requests.removeFirst().assertCredentials(sent = true)
                val redirected = foreign.requests.removeFirst()
                redirected.assertCredentials(sent = false)
                assertEquals("/end", redirected.path)
                assertEquals("application/json", redirected.header("Accept"))
                assertEquals("fr", redirected.header("Accept-Language"))
                assertEquals("sample/1", redirected.header("User-Agent"))
                assertEquals(foreign.url.removePrefix("http://"), redirected.header("Host"))
            }
        }

    @Test
    fun aRedirectOnTheSameOriginKeepsEveryHeader() =
        withServers { api, _ ->
            for (location in listOf("/end", "${api.url}/end")) {
                api.redirects["/start"] = 302 to location
                client(api).execute(request("GET"), setOf(200))
            }

            assertEquals(listOf("/start", "/end", "/start", "/end"), api.requests.map { it.path })
            for (request in api.requests) request.assertCredentials(sent = true)
        }

    @Test
    fun headersStayDroppedWhenTheChainReturns() =
        withServers { api, foreign ->
            api.redirects["/start"] = 302 to "${foreign.url}/away"
            foreign.redirects["/away"] = 302 to "${api.url}/end"
            // Retries send copies of the request, so the redirect plugin does not see what happens to their headers.
            val clients = listOf(HttpClient(OkHttp), HttpClient(OkHttp) { install(HttpRequestRetry) { noRetry() } })
            for (httpClient in clients) {
                client(api, httpClient).execute(request("GET"), setOf(200))

                api.requests.removeFirst().assertCredentials(sent = true)
                foreign.requests.removeFirst().assertCredentials(sent = false)
                val returned = api.requests.removeFirst()
                assertEquals("/end", returned.path)
                returned.assertCredentials(sent = false)
                httpClient.close()
            }
        }

    @Test
    fun aRedirectedUploadKeepsItsBody() =
        withServers { api, foreign ->
            // Ktor only follows redirects of GET and HEAD, unless the app decides otherwise.
            api.redirects["/start"] = 307 to "${foreign.url}/end"
            val parts = MultipartBody(mapOf("file" to MultipartBody.Part.bytes("payload".encodeToByteArray(), "a.txt")))
            for (body in listOf("hello", parts)) {
                val refused = assertFailsWith<ApiError.UnexpectedStatusCode> { client(api).execute(request("POST", body), setOf(200)) }
                assertEquals(307, refused.statusCode)
                api.requests.clear()

                val httpClient = HttpClient(OkHttp) { install(HttpRedirect) { checkHttpMethod = false } }
                client(api, httpClient).postMultipart(request("POST", body), null, setOf(200))

                val sent = api.requests.removeFirst()
                val redirected = foreign.requests.removeFirst()
                sent.assertCredentials(sent = true)
                redirected.assertCredentials(sent = false)
                assertEquals("POST", redirected.method)
                assertEquals(sent.header("Content-Type"), redirected.header("Content-Type"))
                assertEquals(sent.body, redirected.body)
                httpClient.close()
            }
        }

    @Test
    fun anEventStreamDropsTheHeadersOfTheApp() =
        withServers { api, foreign ->
            api.redirects["/showcase/events/reports"] = 307 to "${foreign.url}/end"
            val httpClient = HttpClient(OkHttp) { install(HttpRedirect) { checkHttpMethod = false } }
            val request = GenerateReportOperation.Request(body = ReportRequest(query = "sales"))
            val events = ShowcaseEventStreamsApiService(client(api, httpClient)).generateReport(request).toList()

            assertEquals(1, events.size)
            assertEquals("Bearer test", api.requests.single().header("Authorization"))
            val redirected = foreign.requests.single()
            assertNull(redirected.header("Authorization"))
            assertNull(redirected.header("X-Default"))
            assertEquals("text/event-stream", redirected.header("Accept"))
            assertEquals(api.requests.single().body, redirected.body)
            httpClient.close()
        }

    @Test
    fun aRedirectedHandshakeFailsWithTheOkHttpEngine() =
        withServers { api, foreign ->
            for (server in listOf(api, foreign)) {
                api.redirects["/showcase/rooms/lobby/chat"] = 302 to "${server.url}/end"
                assertFailsWith<ProtocolException> { ShowcaseWebSocketsApiService(client(api)).chat(ChatOperation.Request(roomId = "lobby")) }
            }

            assertEquals(List(2) { "/showcase/rooms/lobby/chat" }, api.requests.map { it.path })
            assertEquals(0, foreign.requests.size)
        }

    @Test
    fun interceptorsOfTheAppStillRunAndItsCookieStorageDecidesForEachHost() =
        withServers { api, foreign ->
            api.redirects["/start"] = 302 to "${foreign.url}/end"
            val storage =
                object : CookiesStorage {
                    override suspend fun get(requestUrl: Url) =
                        listOf(Cookie("jar", if (foreign.url.endsWith(":${requestUrl.port}")) "foreign" else "api"))

                    override suspend fun addCookie(
                        requestUrl: Url,
                        cookie: Cookie,
                    ) = Unit

                    override fun close() = Unit
                }
            val httpClient = HttpClient(OkHttp) { install(HttpCookies) { this.storage = storage } }
            httpClient.plugin(HttpSend).intercept { request ->
                request.headers["X-Interceptor"] = "secret"
                execute(request)
            }
            // Several API clients can share one HttpClient.
            client(api, httpClient)
            client(api, httpClient).execute(request("GET"), setOf(200))

            assertEquals("secret", api.requests.single().header("X-Interceptor"))
            assertEquals("jar=api", api.requests.single().header("Cookie"))
            assertNull(foreign.requests.single().header("X-Interceptor"))
            assertEquals("jar=foreign", foreign.requests.single().header("Cookie"))
            httpClient.close()
        }

    @Test
    fun anInterceptorThatChoosesAnotherServerKeepsTheHeaders() =
        withServers { api, foreign ->
            val httpClient = HttpClient(OkHttp)
            httpClient.plugin(HttpSend).intercept { request ->
                execute(request)
                request.url.port = Url(foreign.url).port
                execute(request)
            }
            client(api, httpClient).execute(request("GET"), setOf(200))

            api.requests.single().assertCredentials(sent = true)
            foreign.requests.single().assertCredentials(sent = true)
            httpClient.close()
        }

    @Test
    fun theRedirectSettingsOfTheAppApply() =
        withServers { api, foreign ->
            api.redirects["/start"] = 302 to "${foreign.url}/end"
            val httpClient = HttpClient(OkHttp) { followRedirects = false }
            val failure = assertFailsWith<ApiError.UnexpectedStatusCode> { client(api, httpClient).execute(request("GET"), setOf(200)) }

            assertEquals(302, failure.statusCode)
            assertEquals(1, api.requests.size)
            assertEquals(0, foreign.requests.size)
            httpClient.close()
        }

    @Test
    fun aRedirectLoopEnds() =
        withServers { api, _ ->
            api.redirects["/start"] = 302 to "/start"
            assertFailsWith<SendCountExceedException> { client(api).execute(request("GET"), setOf(200)) }
            assertEquals(20, api.requests.size)
        }

    private fun request(
        method: String,
        body: Any? = null,
    ) = object : ApiRequestConvertible {
        override fun toApiRequest() =
            ApiRequest(
                method = method,
                path = ApiRequestPath.Relative("/start"),
                headers = CREDENTIALS + mapOf("Accept-Language" to "fr", "User-Agent" to "sample/1"),
                body = body,
                bodyType = if (body is String) apiBodySerializer<String>() else null,
                accept = "application/json",
            )
    }

    private val sharedHttpClient = HttpClient(OkHttp)

    private fun client(
        api: Server,
        httpClient: HttpClient = sharedHttpClient,
    ) = KtorRestClient(
        httpClient = httpClient,
        baseUrlProvider = { api.url },
        apiKeyProvider = { "Bearer test" },
        defaultHttpHeaderProvider = { mapOf("X-Default" to "default") },
    )

    private fun withServers(block: suspend (api: Server, foreign: Server) -> Unit) =
        runBlocking {
            try {
                withTimeout(30.seconds) { withServer { api -> withServer { foreign -> block(api, foreign) } } }
            } finally {
                sharedHttpClient.close()
            }
        }

    private suspend fun withServer(block: suspend (Server) -> Unit) {
        val redirects = ConcurrentHashMap<String, Pair<Int, String>>()
        val requests = CopyOnWriteArrayList<Received>()
        val server =
            embeddedServer(CIO, port = 0) {
                intercept(ApplicationCallPipeline.Plugins) {
                    // Copied because the server reuses the memory of the headers after the call.
                    val headers = call.request.headers.toMap()
                    val path = call.request.path()
                    // The body of an upgrade never ends.
                    val body = if (call.request.headers["Upgrade"] == null) call.receiveText() else ""
                    requests.add(Received(call.request.httpMethod.value, path, headers, body))
                    val redirect = redirects[path]
                    when {
                        redirect != null -> {
                            call.response.header(HttpHeaders.Location, redirect.second)
                            call.respondText("moved", status = HttpStatusCode.fromValue(redirect.first))
                        }
                        call.request.headers["Accept"] == "text/event-stream" ->
                            call.respondText("event: progress\ndata: {\"percent\":50.0}\n\n", ContentType.Text.EventStream)
                        else -> call.respondText("{}", ContentType.Application.Json)
                    }
                    finish()
                }
            }.startSuspend(wait = false)
        try {
            val port = server.engine.resolvedConnectors().first().port
            block(Server("http://127.0.0.1:$port", redirects, requests))
        } finally {
            server.stopSuspend(gracePeriodMillis = 0, timeoutMillis = 1_000)
        }
    }

    private companion object {
        val CREDENTIALS = mapOf("Authorization" to "Bearer test", "Cookie" to "session=1", "X-Api-Key" to "key")
    }
}
