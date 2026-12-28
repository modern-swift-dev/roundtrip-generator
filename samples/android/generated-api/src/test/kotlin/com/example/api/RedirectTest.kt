package com.example.api

import com.example.api.showcase.eventstreams.ShowcaseEventStreamsApiService
import com.example.api.showcase.eventstreams.models.ReportRequest
import com.example.api.showcase.websockets.ShowcaseWebSocketsApiService
import kotlinx.coroutines.flow.toList
import kotlinx.coroutines.runBlocking
import okhttp3.Cookie
import okhttp3.CookieJar
import okhttp3.HttpUrl
import okhttp3.OkHttpClient
import okhttp3.WebSocket
import okhttp3.WebSocketListener
import okhttp3.mockwebserver.Dispatcher
import okhttp3.mockwebserver.MockResponse
import okhttp3.mockwebserver.MockWebServer
import okhttp3.mockwebserver.RecordedRequest
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test

/** A redirect to another origin, such as another port, does not carry the app's headers. */
class RedirectTest {
    private val api = MockWebServer()
    private val foreign = MockWebServer()
    private val baseHttpClient = OkHttpClient()

    /** Redirects by path. Every other request succeeds. */
    private val redirects = mutableMapOf<String, Redirect>()

    private class Redirect(
        val status: Int,
        val location: String,
    )

    @Before
    fun setUp() {
        for (server in listOf(api, foreign)) {
            server.dispatcher =
                object : Dispatcher() {
                    override fun dispatch(request: RecordedRequest): MockResponse {
                        val redirect = redirects[request.path?.substringBefore("?")]
                        return when {
                            redirect != null -> {
                                MockResponse()
                                    .setResponseCode(redirect.status)
                                    .setHeader("Location", redirect.location)
                                    .setBody("moved")
                            }

                            request.getHeader("Upgrade") == "websocket" -> {
                                MockResponse().withWebSocketUpgrade(ClosingListener)
                            }

                            request.getHeader("Accept") == "text/event-stream" -> {
                                MockResponse()
                                    .setHeader("Content-Type", "text/event-stream")
                                    .setBody("event: progress\ndata: {\"percent\":50.0}\n\n")
                            }

                            else -> {
                                MockResponse().setBody("{}")
                            }
                        }
                    }
                }
            server.start()
        }
    }

    @After
    fun tearDown() {
        api.shutdown()
        foreign.shutdown()
        baseHttpClient.dispatcher.executorService.shutdown()
        baseHttpClient.connectionPool.evictAll()
    }

    @Test
    fun aRedirectToAnotherOriginDropsTheHeadersOfTheApp() =
        runBlocking {
            for (status in listOf(301, 302, 303, 307, 308)) {
                redirects["/start"] = Redirect(status, foreign.url("/end").toString())
                client().execute(request("GET"), setOf(200))

                api.takeRequest().assertCredentials(sent = true)
                val redirected = foreign.takeRequest()
                redirected.assertCredentials(sent = false)
                assertEquals("/end", redirected.path)
                assertEquals("application/json", redirected.getHeader("Accept"))
                assertEquals("fr", redirected.getHeader("Accept-Language"))
                assertEquals("sample/1", redirected.getHeader("User-Agent"))
                assertEquals(foreign.url("/").let { "${it.host}:${it.port}" }, redirected.getHeader("Host"))
            }
        }

    @Test
    fun aRedirectOnTheSameOriginKeepsEveryHeader() =
        runBlocking {
            for (location in listOf("/end", api.url("/end").toString())) {
                redirects["/start"] = Redirect(302, location)
                client().execute(request("GET"), setOf(200))

                repeat(2) { api.takeRequest().assertCredentials(sent = true) }
            }
        }

    @Test
    fun headersStayDroppedWhenTheChainReturns() =
        runBlocking {
            redirects["/start"] = Redirect(302, foreign.url("/away").toString())
            redirects["/away"] = Redirect(302, api.url("/end").toString())
            client().execute(request("GET"), setOf(200))

            api.takeRequest().assertCredentials(sent = true)
            foreign.takeRequest().assertCredentials(sent = false)
            val returned = api.takeRequest()
            assertEquals("/end", returned.path)
            returned.assertCredentials(sent = false)
        }

    @Test
    fun theMethodAndBodyFollowTheRulesOfOkHttp() =
        runBlocking {
            for ((status, method) in mapOf(302 to "GET", 303 to "GET", 307 to "POST", 308 to "POST")) {
                for (server in listOf(api, foreign)) {
                    redirects["/start"] = Redirect(status, server.url("/end").toString())
                    client().execute(request("POST", body = "hello"), setOf(200))

                    assertEquals("\"hello\"", api.takeRequest().body.readUtf8())
                    val redirected = server.takeRequest()
                    redirected.assertCredentials(sent = server === api)
                    assertEquals("$status", method, redirected.method)
                    assertEquals(if (method == "POST") "\"hello\"" else "", redirected.body.readUtf8())
                    val type = redirected.getHeader("Content-Type")?.substringBefore(";")
                    assertEquals(if (method == "POST") "application/json" else null, type)
                    assertEquals(if (method == "POST") "7" else null, redirected.getHeader("Content-Length"))
                }
            }
        }

    @Test
    fun aMultipartUploadIsSentAgainWithoutTheHeadersOfTheApp() =
        runBlocking {
            redirects["/start"] = Redirect(307, foreign.url("/end").toString())
            val parts = MultipartBody(mapOf("file" to MultipartBody.Part.bytes("payload".toByteArray(), "a.txt")))
            client().postMultipart(request("POST", body = parts), null, setOf(200))

            val sent = api.takeRequest()
            val redirected = foreign.takeRequest()
            sent.assertCredentials(sent = true)
            redirected.assertCredentials(sent = false)
            assertEquals(sent.getHeader("Content-Type"), redirected.getHeader("Content-Type"))
            assertEquals(sent.body.readUtf8(), redirected.body.readUtf8())
        }

    @Test
    fun anEventStreamDropsTheHeadersOfTheApp() =
        runBlocking {
            redirects["/showcase/events/reports"] = Redirect(307, foreign.url("/end").toString())
            val events =
                ShowcaseEventStreamsApiService(client()).generateReport(body = ReportRequest(query = "sales")).toList()

            assertEquals(1, events.size)
            assertEquals("Bearer test", api.takeRequest().getHeader("Authorization"))
            val redirected = foreign.takeRequest()
            assertNull(redirected.getHeader("Authorization"))
            assertNull(redirected.getHeader("X-Default"))
            assertEquals("text/event-stream", redirected.getHeader("Accept"))
            assertEquals("{\"query\":\"sales\"}", redirected.body.readUtf8())
        }

    @Test
    fun aMessageChannelDropsTheHeadersOfTheApp() =
        runBlocking {
            for (server in listOf(api, foreign)) {
                redirects["/showcase/rooms/lobby/chat"] = Redirect(302, server.url("/end").toString())
                val channel = ShowcaseWebSocketsApiService(client()).chat(roomId = "lobby", clientVersion = "2.1")
                channel.close()

                api.takeRequest()
                val redirected = server.takeRequest()
                val expected = if (server === api) listOf("Bearer test", "2.1", "default") else List(3) { null }
                assertEquals(
                    expected,
                    listOf("Authorization", "X-Client-Version", "X-Default").map { redirected.getHeader(it) },
                )
            }
        }

    @Test
    fun headersOfInterceptorsAreDroppedAndTheCookieJarDecidesForEachHost() =
        runBlocking {
            val jar =
                object : CookieJar {
                    override fun saveFromResponse(
                        url: HttpUrl,
                        cookies: List<Cookie>,
                    ) = Unit

                    override fun loadForRequest(url: HttpUrl): List<Cookie> =
                        if (url.port == foreign.port) listOf(Cookie.parse(url, "foreign=1")!!) else emptyList()
                }
            val httpClient =
                baseHttpClient
                    .newBuilder()
                    .cookieJar(jar)
                    .addInterceptor { chain ->
                        chain.proceed(
                            chain
                                .request()
                                .newBuilder()
                                .header("X-Interceptor", "secret")
                                .build(),
                        )
                    }.build()
            redirects["/start"] = Redirect(302, foreign.url("/end").toString())
            client(httpClient).execute(request("GET"), setOf(200))

            assertEquals("secret", api.takeRequest().getHeader("X-Interceptor"))
            val redirected = foreign.takeRequest()
            assertNull(redirected.getHeader("X-Interceptor"))
            assertEquals("foreign=1", redirected.getHeader("Cookie"))
        }

    @Test
    fun theRedirectSettingsOfTheAppApply() =
        runBlocking {
            val settings =
                listOf(
                    "/end" to baseHttpClient.newBuilder().followRedirects(false).build(),
                    "https://localhost:1/" to baseHttpClient.newBuilder().followSslRedirects(false).build(),
                )
            for ((location, httpClient) in settings) {
                redirects["/start"] = Redirect(302, location)
                val failure = runCatching { client(httpClient).execute(request("GET"), setOf(200)) }.exceptionOrNull()

                assertEquals(302, (failure as ApiError.UnexpectedStatusCode).statusCode)
                assertEquals("moved", failure.response?.body?.decodeToString())
            }
            assertEquals(2, api.requestCount)
        }

    @Test
    fun aRedirectLoopEnds() =
        runBlocking {
            redirects["/start"] = Redirect(302, "/start")
            val failure = runCatching { client().execute(request("GET"), setOf(200)) }.exceptionOrNull()

            assertTrue("$failure", failure is ApiError.Transport)
            assertEquals(21, api.requestCount)
        }

    private fun RecordedRequest.assertCredentials(sent: Boolean) {
        for ((name, value) in CREDENTIALS + ("X-Default" to "default")) {
            assertEquals(name, value.takeIf { sent }, getHeader(name))
        }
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

    private fun client(httpClient: OkHttpClient = baseHttpClient) =
        createRestClient(
            httpClient = httpClient,
            baseUrlProvider = BaseUrlProvider { api.url("/").toString() },
            apiKeyProvider = ApiKeyProvider { "Bearer test" },
            defaultHttpHeaderProvider = DefaultHttpHeaderProvider { mapOf("X-Default" to "default") },
        )

    /** Answers the client's close, so that the server can shut down. */
    private object ClosingListener : WebSocketListener() {
        override fun onClosing(
            webSocket: WebSocket,
            code: Int,
            reason: String,
        ) {
            webSocket.close(code, reason)
        }
    }

    private companion object {
        val CREDENTIALS =
            mapOf("Authorization" to "Bearer test", "Cookie" to "session=1", "X-Api-Key" to "key")
    }
}
