package com.example.wire

import com.example.wire.wire.bodies.WireBodiesController
import com.example.wire.wire.bodies.WireBodiesService
import com.example.wire.wire.bodies.models.Binaries
import com.example.wire.wire.bodies.models.Circle
import com.example.wire.wire.bodies.models.ClosedFigure
import com.example.wire.wire.bodies.models.OpenFigure
import com.example.wire.wire.bodies.models.Square
import com.example.wire.wire.bodies.models.Tag
import org.junit.jupiter.api.Assertions.assertArrayEquals
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertNotEquals
import org.junit.jupiter.api.BeforeEach
import org.junit.jupiter.api.Test
import org.junit.jupiter.params.ParameterizedTest
import org.junit.jupiter.params.provider.CsvSource
import org.junit.jupiter.params.provider.MethodSource
import org.springframework.beans.factory.annotation.Value
import org.springframework.boot.SpringBootConfiguration
import org.springframework.boot.autoconfigure.EnableAutoConfiguration
import org.springframework.boot.test.context.SpringBootTest
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Import
import kotlin.reflect.full.memberProperties
import java.lang.reflect.InvocationHandler
import java.lang.reflect.Proxy
import java.net.URI
import java.net.http.HttpClient
import java.net.http.HttpRequest
import java.net.http.HttpResponse

@SpringBootTest(classes = [JsonBodiesHttpTest.App::class], webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
class JsonBodiesHttpTest {
    @Value("\${local.server.port}")
    var port: Int = 0

    @SpringBootConfiguration
    @EnableAutoConfiguration
    @Import(WireBodiesController::class, GeneratedSerializationConfiguration::class)
    class App {
        /** Answers every operation with the body it received. */
        @Bean
        fun service(): WireBodiesService =
            Proxy.newProxyInstance(
                WireBodiesService::class.java.classLoader,
                arrayOf(WireBodiesService::class.java),
                InvocationHandler { _, _, arguments ->
                    val request = arguments[0]
                    received = request::class.memberProperties.single { it.name == "body" }.getter.call(request)
                    failure?.let { throw it }
                    GeneratedResponse(received)
                },
            ) as WireBodiesService
    }

    @BeforeEach
    fun reset() {
        received = null
        failure = null
    }

    private fun post(
        path: String,
        body: String,
    ): HttpResponse<String> =
        HttpClient.newHttpClient().send(
            HttpRequest
                .newBuilder(URI("http://localhost:$port/wire/bodies/$path"))
                .header("Content-Type", "application/json")
                .POST(HttpRequest.BodyPublishers.ofString(body))
                .build(),
            HttpResponse.BodyHandlers.ofString(),
        )

    private fun assertEchoes(
        path: String,
        body: String,
    ) {
        val response = post(path, body)
        assertEquals("200 $body", "${response.statusCode()} ${response.body()}", path)
        assertEquals("application/json", response.headers().firstValue("Content-Type").orElse(null), path)
    }

    @ParameterizedTest
    @MethodSource("values")
    fun aValueHasTheSameJsonAsABodyInAListInAMapAndAsAProperty(
        name: String,
        json: String,
    ) {
        assertEchoes("values", """{"$name":$json}""")
        assertEchoes(name, json)
        assertEchoes("$name/list", "[$json,$json]")
        assertEchoes("$name/map", """{"a":$json}""")
    }

    @ParameterizedTest
    @MethodSource("malformedValues")
    fun aMalformedValueAnswers400(
        name: String,
        json: String,
    ) {
        for ((path, body) in listOf(
            "values" to """{"$name":$json}""",
            name to json,
            "$name/list" to "[$json]",
            "$name/map" to """{"a":$json}""",
        )) {
            assertEquals(400, post(path, body).statusCode(), "$path $body")
            assertEquals(null, received, "$path $body reached the service")
        }
    }

    @ParameterizedTest
    @CsvSource(delimiter = ' ', quoteCharacter = '~', value = ["shape []", "shape {\"kind\":[\"circle\"]}", "values {", "string ~~", "int/list {}"])
    fun aBodyOfAnotherShapeAnswers400(
        path: String,
        body: String,
    ) {
        assertEquals(400, post(path, body).statusCode())
    }

    @Test
    fun anUnknownVariantIsEchoedUnchanged() {
        assertEchoes(
            "named-shape",
            """{"size":{"sides":[3,null,1.5,9007199254740993,{"a":true}]},"kind":"polygon","CamelKey":"x","snake_key":null}""",
        )
    }

    @ParameterizedTest
    @CsvSource(
        delimiter = ' ',
        quoteCharacter = '~',
        value = [
            """{"kind":"circle","created_at":"a","size":{"radius":"x"}}""",
            """{"kind":"circle","created_at":"a","size":{}}""",
            """{"kind":"circle","created_at":"a"}""",
            """{"kind":"circle","size":{"radius":1.5}}""",
            """{"created_at":"a"}""",
            """{"kind":5}""",
            """{"kind":null}""",
            "[]",
            "5",
            "\"circle\"",
            "null",
        ],
    )
    fun aMalformedVariantAnswers400(body: String) {
        assertEquals(400, post("named-shape", body).statusCode())
        assertEquals(null, received)
    }

    @Test
    fun binaryDataIsBase64Everywhere() {
        assertEchoes("binary/nullable-map", """{"a":"AQID","b":null}""")
        assertEchoes("binary/lists", """{"a":["AQID",""],"b":[]}""")
        assertEchoes("binary/localized", """{"values":{"en":"AQID"}}""")
        assertEchoes("binaries", BINARIES)
        assertEchoes("binary-payload", """{"previews":["AQID"],"data":"AQID","kind":"one"}""")
        assertEchoes("binary-payload", """{"previews":[],"data":["AQID"],"kind":"many"}""")
        assertEquals(400, post("binary/lists", """{"a":[[1,2,3]]}""").statusCode())
    }

    @Test
    fun aTimeMayBeReceivedWithoutSeconds() {
        assertEquals("\"09:00:00\"", post("time", "\"09:00\"").body())
        assertEquals("""{"time":"09:00:00"}""", post("values", """{"time":"09:00"}""").body())
    }

    @Test
    fun modelsWithEqualBinaryDataAreEqual() {
        val json = GeneratedJson.instance
        val model = json.decodeFromString<Binaries>(BINARIES)
        assertEquals(model, model.copy())
        assertEquals(json.decodeFromString<Binaries>(BINARIES), model)
        assertEquals(json.decodeFromString<Binaries>(BINARIES).hashCode(), model.hashCode())
        val byteArray = byteArrayOf(1)
        for (different in listOf(
            model.copy(other = "x"),
            model.copy(direct = byteArray),
            model.copy(list = listOf(byteArray)),
            model.copy(nullableMap = mapOf("a" to byteArrayOf(1, 2, 3), "c" to null)),
            model.copy(lists = mapOf("a" to listOf(byteArray))),
            model.copy(patch = PatchableValue.Modified(byteArray)),
            model.copy(patchList = PatchableValue.Unmodified),
            model.copy(localized = LocalizedData(mapOf("en" to byteArray))),
        )) {
            assertNotEquals(model, different)
        }
    }

    @Test
    fun everyPropertyKeepsItsWireName() {
        assertEchoes(
            "names",
            """{"created_at":"a","URL":"b","class":"c","owned_by":{"full_name":"d"},"phone_number":"e"}""",
        )
        assertEchoes("named-shape", """{"created_at":"a","size":{"radius":1.5},"kind":"circle"}""")
    }

    @Test
    fun namesThatClashWithGeneratedMembersKeepTheirWireValue() {
        assertEchoes("members", """{"role":"companion","first":-1,"second":1}""")
        assertEchoes("members", """{"role":"serializer","first":1,"second":1}""")
        assertEchoes("tag", """{"id":"a","value":{"id":1},"kind":"companion"}""")
        assertEchoes("tag", """{"id":"b","value":{"id":2},"kind":"serializer"}""")
        assertEquals("b", (received as Identifiable<*>).id)
        assertEquals("__garbage__", Tag.Garbage().id)
    }

    @Test
    fun aVariantNamedLikeATypeHoldsItsPayload() {
        val variants =
            listOf(
                Triple("""{"value":{"radius":1.5},"kind":"circle"}""", OpenFigure.Circle(Circle(1.5)), ClosedFigure.Circle(Circle(1.5))),
                Triple("""{"value":{"side":2.5},"kind":"box"}""", OpenFigure.Box(Square(2.5)), ClosedFigure.Box(Square(2.5))),
                Triple(
                    """{"value":[{"radius":1.5}],"kind":"square"}""",
                    OpenFigure.Square(listOf(Circle(1.5))),
                    ClosedFigure.Square(listOf(Circle(1.5))),
                ),
                Triple("""{"value":"a","kind":"string"}""", OpenFigure.String("a"), ClosedFigure.String("a")),
            )
        for ((json, open, closed) in variants) {
            assertEchoes("open-figure", json)
            assertEquals(open, received)
            assertEchoes("closed-figure", json)
            assertEquals(closed, received)
        }
    }

    @Test
    fun theServiceReceivesTheValueRatherThanItsJson() {
        post("string", "\"a\\\"b\"")
        assertEquals("a\"b", received)

        post("binary", "\"AQID\"")
        assertArrayEquals(byteArrayOf(1, 2, 3), received as ByteArray)

        post("uint/list", "[18446744073709551615]")
        assertEquals(listOf(ULong.MAX_VALUE), received)
    }

    @Test
    fun anExceptionOfTheServiceStillAnswers500() {
        failure = IllegalArgumentException("not the client's fault")

        assertEquals(500, post("string", "\"abc\"").statusCode())
        assertEquals("abc", received)
    }

    companion object {
        private const val BINARIES =
            """{"result":"r","other":"o","direct":"AQID","optional":"/w==","list":["AQID",""]""" +
                ""","map":{"a":"AQID"},"nullable_map":{"a":"AQID","b":null},"lists":{"a":["AQID"]}""" +
                ""","patch":"AQID","patch_list":["AQID"],"localized":{"values":{"en":"AQID"}}}"""

        @Volatile
        private var received: Any? = null

        @Volatile
        private var failure: RuntimeException? = null

        @JvmStatic
        fun values(): List<Array<String>> =
            listOf(
                arrayOf("string", "\"abc\""),
                arrayOf("string", "\"\""),
                arrayOf("uuid", "\"0b0e4a5c-8f0f-4a55-9d53-6b7a3f1e2d4c\""),
                arrayOf("url", "\"https://example.com/a?b=c\""),
                arrayOf("binary", "\"AQID\""),
                arrayOf("instant", "\"2024-01-02T03:04:05Z\""),
                arrayOf("day", "\"2024-01-02\""),
                arrayOf("time", "\"03:04:05\""),
                arrayOf("time", "\"09:00:00\""),
                arrayOf("int", "-5"),
                arrayOf("int", "5000000000"),
                arrayOf("double", "1.5"),
                arrayOf("uint", "18446744073709551615"),
                arrayOf("uint64", "18446744073709551615"),
                arrayOf("level", "5000000000"),
            )

        @JvmStatic
        fun malformedValues(): List<Array<String>> =
            listOf(
                arrayOf("string", "not json"),
                arrayOf("string", "{}"),
                arrayOf("uuid", "abc"),
                arrayOf("url", "[]"),
                arrayOf("binary", "\"***\""),
                arrayOf("binary", "[1,2,3]"),
                arrayOf("instant", "\"nope\""),
                arrayOf("day", "\"2024-13-99\""),
                arrayOf("time", "\"99:00\""),
                arrayOf("int", "\"x\""),
                arrayOf("int", "1.5"),
                arrayOf("int", "9223372036854775808"),
                arrayOf("double", "{}"),
                arrayOf("uint", "-1"),
                arrayOf("uint", "18446744073709551616"),
                arrayOf("uint64", "18446744073709551616"),
                arrayOf("level", "7"),
            )
    }
}
