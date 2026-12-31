package com.example.wire

import com.example.api.AllowAllGeneratedSecurityMiddleware
import com.example.api.GeneratedApiApplication
import com.example.api.showcase.parameters.NotImplementedShowcaseParametersService
import com.example.api.showcase.parameters.ShowcaseParametersEchoNamesEvent
import com.example.api.showcase.parameters.ShowcaseParametersEchoNamesRequest
import com.example.api.showcase.parameters.ShowcaseParametersEchoPartsRequest
import com.example.api.showcase.parameters.ShowcaseParametersEchoTimesRequest
import com.example.api.showcase.parameters.ShowcaseParametersService
import com.example.api.showcase.parameters.models.TimeEcho
import com.example.wire.wire.parameters.WireParametersChannelRequest
import com.example.wire.wire.parameters.WireParametersChannelServerMessage
import com.example.wire.wire.parameters.WireParametersController
import com.example.wire.wire.parameters.WireParametersService
import kotlinx.coroutines.flow.flowOf
import kotlinx.serialization.json.Json
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Test
import org.junit.jupiter.params.ParameterizedTest
import org.junit.jupiter.params.provider.CsvSource
import org.junit.jupiter.params.provider.ValueSource
import org.springframework.beans.factory.annotation.Value
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.boot.test.context.TestConfiguration
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Import
import java.lang.reflect.InvocationHandler
import java.lang.reflect.Proxy
import java.net.URI
import java.net.URLEncoder
import java.net.http.HttpClient
import java.net.http.HttpRequest
import java.net.http.HttpResponse
import java.net.http.WebSocket
import java.util.concurrent.CompletableFuture
import java.util.concurrent.CompletionStage
import java.util.concurrent.TimeUnit
import kotlin.reflect.full.memberProperties
import kotlin.reflect.full.primaryConstructor

/** Runs in the generated application, whose web server decides which paths reach a controller. */
@SpringBootTest(
    classes = [GeneratedApiApplication::class, ParametersHttpTest.Wire::class],
    webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT,
)
class ParametersHttpTest {
    @Value("\${local.server.port}")
    var port: Int = 0

    @TestConfiguration
    @Import(WireParametersController::class, GeneratedMessageChannels::class)
    class Wire {
        @Bean
        fun security() = AllowAllGeneratedSecurityMiddleware()

        /** Answers every operation with the parameters it received, in the contract's order. */
        @Bean
        fun service(): WireParametersService =
            Proxy.newProxyInstance(
                WireParametersService::class.java.classLoader,
                arrayOf(WireParametersService::class.java),
                InvocationHandler { _, _, arguments ->
                    val request = arguments[0]
                    if (request is WireParametersChannelRequest) {
                        flowOf(WireParametersChannelServerMessage.Text("${request.text} ${request.ids}"))
                    } else {
                        val values = request::class.memberProperties.associate { it.name to it.getter.call(request) }
                        GeneratedResponse(
                            request::class
                                .primaryConstructor!!
                                .parameters
                                .joinToString(" ") { values[it.name].toString() },
                        )
                    }
                },
            ) as WireParametersService

        @Bean
        fun showcase(): ShowcaseParametersService =
            object : ShowcaseParametersService by NotImplementedShowcaseParametersService() {
                override suspend fun echoTimes(request: ShowcaseParametersEchoTimesRequest): com.example.api.GeneratedResponse<TimeEcho> {
                    val parameters = listOfNotNull(request.pathTime, request.queryTime, request.headerTime, request.cookieTime)
                    return com.example.api.GeneratedResponse(TimeEcho(request.body.days, request.body.times + parameters))
                }

                override suspend fun echoNames(request: ShowcaseParametersEchoNamesRequest) =
                    com.example.api.GeneratedResponse(
                        flowOf<ShowcaseParametersEchoNamesEvent>(
                            ShowcaseParametersEchoNamesEvent.Names(
                                listOf(request.service) + request.values +
                                    listOfNotNull(
                                        request.security,
                                        request.request,
                                        request.eventStreams,
                                        request.client,
                                        request.cookies,
                                        request.headers,
                                        request.apiKey,
                                    ),
                            ),
                        ),
                    )

                override suspend fun echoParts(request: ShowcaseParametersEchoPartsRequest) =
                    com.example.api.GeneratedResponse(request.body.map { (name, part) -> "$name=${part?.bytes?.decodeToString()}" })
            }
    }

    private val client = HttpClient.newHttpClient()

    private fun encode(value: String) = URLEncoder.encode(value, Charsets.UTF_8).replace("+", "%20")

    private fun get(
        path: String,
        headers: Map<String, String> = emptyMap(),
    ): String {
        val request = HttpRequest.newBuilder(URI("http://localhost:$port/wire/parameters/$path"))
        headers.forEach { (name, value) -> request.header(name, value) }
        val response = client.send(request.build(), HttpResponse.BodyHandlers.ofString())
        return if (response.statusCode() == 200) Json.decodeFromString<String>(response.body()) else response.statusCode().toString()
    }

    private fun getUnsigned(
        type: String,
        inPath: String,
        inQuery: String,
        inHeader: String,
        inCookie: String,
    ) = get(
        "$type/${encode(inPath)}?in_query=${encode(inQuery)}",
        mapOf("X-In-Header" to inHeader, "Cookie" to "in_cookie=${encode(inCookie)}"),
    )

    @ParameterizedTest
    @CsvSource("uint,18446744073709551615", "uint16,65535", "uint32,4294967295", "uint64,18446744073709551615")
    fun unsignedParametersAcceptTheirWholeRangeAndNothingElse(
        type: String,
        maximum: String,
    ) {
        assertEquals("0 0 0 0", getUnsigned(type, "0", "0", "0", "0"))
        assertEquals("$maximum $maximum $maximum $maximum", getUnsigned(type, maximum, maximum, maximum, maximum))
        assertEquals("[0, $maximum] [$maximum] [0, 1, 2] [$maximum, 0]", getUnsigned("${type}_list", "0,$maximum", maximum, "0, 1, 2", "$maximum,0"))

        val tooLarge = (maximum.toBigInteger() + 1.toBigInteger()).toString()
        for (invalid in listOf("-1", tooLarge, "x", "1.5")) {
            for (location in 0..3) {
                val values = List(4) { if (it == location) invalid else "1" }
                assertEquals("400", getUnsigned(type, values[0], values[1], values[2], values[3]), "$type $values")
                val lists = values.map { "1,$it" }
                assertEquals("400", getUnsigned("${type}_list", lists[0], lists[1], lists[2], lists[3]), "${type}_list $lists")
            }
        }
    }

    @Test
    fun repeatedQueryParametersFormAnUnsignedArray() {
        assertEquals(
            "[1] [2, 4294967295] [3] [4]",
            get("uint_list/1?in_query=2&in_query=4294967295", mapOf("X-In-Header" to "3", "Cookie" to "in_cookie=4")),
        )
    }

    @Test
    fun missingIntegersUseTheirDefault() {
        assertEquals("null null 4000000000 [1, 18446744073709551615] 5000000000 [${Long.MIN_VALUE}, ${Long.MAX_VALUE}]", get("defaults"))
        assertEquals("5 [6] 7 [8] 9 [10]", get("defaults?optional=5&optional_list=6&defaulted=7&defaulted_list=8&defaulted_int=9&defaulted_ints=10"))
        assertEquals("400", get("uint/1", mapOf("X-In-Header" to "1", "Cookie" to "in_cookie=1")))
    }

    @ParameterizedTest
    @ValueSource(strings = ["", ":00"])
    fun timesAreReadWithOrWithoutSecondsAndWrittenWithThem(seconds: String) {
        val request =
            HttpRequest
                .newBuilder(URI("http://localhost:$port/showcase/parameters/times/09:00$seconds?query_time=10:00$seconds"))
                .header("Content-Type", "application/json")
                .header("X-Time", "11:00$seconds")
                .header("Cookie", "cookie_time=12:00$seconds")
                .POST(HttpRequest.BodyPublishers.ofString("""{"days":[],"times":["08:00$seconds"]}"""))
                .build()
        val response = client.send(request, HttpResponse.BodyHandlers.ofString())
        assertEquals("""{"days":[],"times":["08:00:00","09:00:00","10:00:00","11:00:00","12:00:00"]}""", response.body())
    }

    @ParameterizedTest
    @ValueSource(strings = ["a/b", "/", "a\\b", "\\", "../b", "a/../b", "100%", "%2F", "a%5Cb", "a;b c+d.é"])
    fun pathValuesReachTheServiceUnchanged(text: String) {
        assertEquals(text, get("text/${encode(text)}"))
        assertEquals("""{"type":"text","data":${Json.encodeToString("$text [0, 4294967295]")}}""", firstMessage("text/${encode(text)}/channel/0,4294967295"))
    }

    @Test
    fun anEnumValueMayContainSlashes() {
        assertEquals("SLASHED", get("choice/${encode("a/b\\c")}").uppercase())
        assertEquals("400", get("choice/${encode("a/b")}"))
    }

    @Test
    fun parametersMayBeNamedLikeGeneratedVariables() {
        assertEquals("a/b c", get("values_in_path/a%2Fb?cookies=c"))
        assertEquals("a [c, d]", get("values_in_query?values=a&cookies=c,d"))
        assertEquals("[a, b] c", get("values_in_optional_query?values=a,b", mapOf("X-cookies" to "c")))
        assertEquals("a c", get("values_in_header", mapOf("X-values" to "a", "X-cookies" to "c")))
        assertEquals("a c", get("values_in_optional_header", mapOf("X-values" to "a", "Cookie" to "cookies=c")))
        assertEquals("a c", get("values_in_cookie", mapOf("Cookie" to "values=a; cookies=c")))
        assertEquals("a c", get("values_in_optional_cookie/c", mapOf("Cookie" to "values=a")))
    }

    @Test
    fun parametersMayBeNamedLikeMembersOfTheController() {
        val names = "http://localhost:$port/showcase/parameters/names"
        val stream =
            HttpRequest
                .newBuilder(URI("$names/service?values=a,b&security=security&request=request"))
                .header("X-Event-Streams", "eventStreams")
                .header("X-Client", "client")
                .header("Cookie", "cookies=cookies; headers=headers")
                .header("Authorization", "key")
                .build()
        assertEquals(
            """data: ["service","a","b","security","request","eventStreams","client","cookies","headers","key"]""",
            client.send(stream, HttpResponse.BodyHandlers.ofString()).body().lines().single { it.startsWith("data:") },
        )

        val sections = listOf("service", "security", "eventStreams").joinToString("") { "--b\r\nContent-Disposition: form-data; name=\"$it\"\r\n\r\n$it\r\n" }
        val upload =
            HttpRequest
                .newBuilder(URI(names))
                .header("Content-Type", "multipart/form-data; boundary=b")
                .header("Authorization", "key")
                .POST(HttpRequest.BodyPublishers.ofString("$sections--b--\r\n"))
                .build()
        assertEquals(
            """["service=service","security=security","eventStreams=eventStreams"]""",
            client.send(upload, HttpResponse.BodyHandlers.ofString()).body(),
        )
    }

    private fun firstMessage(path: String): String {
        val message = CompletableFuture<String>()
        val listener =
            object : WebSocket.Listener {
                override fun onText(
                    webSocket: WebSocket,
                    data: CharSequence,
                    last: Boolean,
                ): CompletionStage<*>? {
                    message.complete(data.toString())
                    return null
                }

                override fun onError(
                    webSocket: WebSocket,
                    error: Throwable,
                ) {
                    message.completeExceptionally(error)
                }
            }
        client
            .newWebSocketBuilder()
            .buildAsync(URI("ws://localhost:$port/wire/parameters/$path"), listener)
            .get(5, TimeUnit.SECONDS)
        return message.get(5, TimeUnit.SECONDS)
    }
}
