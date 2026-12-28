package com.example.wire

import com.example.api.ApiError
import com.example.api.ApiKeyProvider
import com.example.api.BaseUrlProvider
import com.example.api.Identifiable
import com.example.api.LocalizedData
import com.example.api.PatchableValue
import com.example.api.createRestClient
import com.example.wire.wire.bodies.WireBodiesApiService
import com.example.wire.wire.bodies.models.Binaries
import com.example.wire.wire.bodies.models.BinaryPayload
import com.example.wire.wire.bodies.models.Circle
import com.example.wire.wire.bodies.models.CircleSize
import com.example.wire.wire.bodies.models.ClosedFigure
import com.example.wire.wire.bodies.models.Label
import com.example.wire.wire.bodies.models.Level
import com.example.wire.wire.bodies.models.Members
import com.example.wire.wire.bodies.models.NamedShape
import com.example.wire.wire.bodies.models.Names
import com.example.wire.wire.bodies.models.OpenFigure
import com.example.wire.wire.bodies.models.Square
import com.example.wire.wire.bodies.models.Tag
import com.example.wire.wire.bodies.models.Values
import kotlinx.coroutines.runBlocking
import kotlinx.datetime.LocalTime
import kotlinx.serialization.json.Json
import okhttp3.OkHttpClient
import okhttp3.mockwebserver.Dispatcher
import okhttp3.mockwebserver.MockResponse
import okhttp3.mockwebserver.MockWebServer
import okhttp3.mockwebserver.RecordedRequest
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertThrows
import org.junit.Before
import org.junit.Test

/** Compares the JSON of whole bodies. The server answers every request with the body it received. */
class JsonBodiesTest {
    private val server = MockWebServer()
    private val httpClient = OkHttpClient()
    private lateinit var service: WireBodiesApiService

    @Volatile
    private var received = ""

    @Before
    fun setUp() {
        server.dispatcher =
            object : Dispatcher() {
                override fun dispatch(request: RecordedRequest): MockResponse {
                    received = request.body.readUtf8()
                    return MockResponse().setBody(received)
                }
            }
        server.start()
        service =
            WireBodiesApiService(
                createRestClient(
                    httpClient = httpClient,
                    baseUrlProvider = BaseUrlProvider { server.url("/").toString() },
                    apiKeyProvider = ApiKeyProvider { null },
                ),
            )
    }

    @After
    fun tearDown() {
        server.shutdown()
        httpClient.dispatcher.executorService.shutdown()
        httpClient.connectionPool.evictAll()
    }

    @Test
    fun everyPropertyKeepsItsWireName() {
        val names =
            Names(
                createdAt = "a",
                uRL = "b",
                `class` = "c",
                ownedBy = Names.NameOwner(fullName = "d"),
                phoneNumber = PatchableValue.Modified("e"),
            )
        assertEchoes(
            """{"created_at":"a","URL":"b","class":"c","owned_by":{"full_name":"d"},"phone_number":"e"}""",
            names,
        ) { names(it).value }
        assertEchoes<NamedShape>(
            """{"created_at":"a","size":{"radius":1.5},"kind":"circle"}""",
            NamedShape.Circle(createdAt = "a", payload = CircleSize(1.5)),
        ) { namedShape(it).value }
    }

    @Test
    fun anUnknownVariantIsEchoedUnchanged() {
        val json =
            """{"size":{"sides":[3,null,9007199254740993,{"a":true}]},"kind":"polygon","CamelKey":"x","snake_key":null}"""
        assertEchoes<NamedShape>(json, NamedShape.Garbage(Json.parseToJsonElement(json))) { namedShape(it).value }
    }

    @Test
    fun aMalformedVariantIsADecodingError() {
        for (json in listOf(
            """{"kind":"circle","created_at":"a","size":{"radius":"x"}}""",
            """{"kind":"circle","created_at":"a"}""",
            """{"kind":"circle","size":{"radius":1.5}}""",
            """{"created_at":"a"}""",
            """{"kind":5}""",
            "[]",
            "5",
        )) {
            // The server echoes the body, so any JSON can be sent as an unknown variant.
            val shape = NamedShape.Garbage(Json.parseToJsonElement(json))
            assertThrows(json, ApiError.Decoding::class.java) {
                runBlocking { service.namedShape(shape) }
            }
        }
    }

    @Test
    fun namesThatClashWithGeneratedMembersKeepTheirWireValue() {
        assertEchoes(
            """{"role":"companion","first":-1,"second":1}""",
            Members(Members.Role.Companion_, Members.Side.Minus1, Members.Side._1),
        ) { members(it).value }
        assertEchoes(
            """{"role":"serializer","first":1,"second":1}""",
            Members(Members.Role.Serializer_, Members.Side._1, Members.Side._1),
        ) { members(it).value }
        assertEchoes<Tag>(
            """{"id":"a","value":{"id":1},"kind":"companion"}""",
            Tag.Companion_("a", Label(1)),
        ) { tag(it).value }
        assertEchoes<Tag>(
            """{"id":"b","value":{"id":2},"kind":"serializer"}""",
            Tag.Serializer_("b", Label(2)),
        ) { tag(it).value }
    }

    @Test
    fun theIdOfADynamicObjectIsItsIdentifier() {
        val tags = listOf<Identifiable<String>>(Tag.Companion_("a", Label(1)), Tag.Garbage())
        assertEquals(listOf("a", "__garbage__"), tags.map { it.id })
    }

    @Test
    fun aVariantNamedLikeATypeHoldsItsPayload() {
        assertEchoes<OpenFigure>(
            """{"value":{"radius":1.5},"kind":"circle"}""",
            OpenFigure.Circle(Circle(1.5)),
        ) { openFigure(it).value }
        assertEchoes<OpenFigure>(
            """{"value":{"side":2.5},"kind":"box"}""",
            OpenFigure.Box(Square(2.5)),
        ) { openFigure(it).value }
        assertEchoes<OpenFigure>(
            """{"value":[{"radius":1.5}],"kind":"square"}""",
            OpenFigure.Square(listOf(Circle(1.5))),
        ) { openFigure(it).value }
        assertEchoes<OpenFigure>(
            """{"value":"a","kind":"string"}""",
            OpenFigure.String("a"),
        ) { openFigure(it).value }
        assertEchoes<ClosedFigure>(
            """{"value":{"radius":1.5},"kind":"circle"}""",
            ClosedFigure.Circle(Circle(1.5)),
        ) { closedFigure(it).value }
        assertEchoes<ClosedFigure>(
            """{"value":{"side":2.5},"kind":"box"}""",
            ClosedFigure.Box(Square(2.5)),
        ) { closedFigure(it).value }
        assertEchoes<ClosedFigure>(
            """{"value":[{"radius":1.5}],"kind":"square"}""",
            ClosedFigure.Square(listOf(Circle(1.5))),
        ) { closedFigure(it).value }
        assertEchoes<ClosedFigure>(
            """{"value":"a","kind":"string"}""",
            ClosedFigure.String("a"),
        ) { closedFigure(it).value }
    }

    @Test
    fun binaryDataIsBase64Everywhere() {
        val bytes = byteArrayOf(1, 2, 3)
        assertEchoes(""""AQID"""", bytes) { binary(it).value }
        assertEchoes("""["AQID",""]""", listOf(bytes, byteArrayOf())) { binaryList(it).value }
        assertEchoes("""{"a":"AQID"}""", mapOf("a" to bytes)) { binaryMap(it).value }
        assertEchoes("""{"a":"AQID","b":null}""", mapOf("a" to bytes, "b" to null)) { binaryNullableMap(it).value }
        assertEchoes("""{"a":["AQID",""],"b":[]}""", mapOf("a" to listOf(bytes, byteArrayOf()), "b" to emptyList())) {
            binaryLists(it).value
        }
        assertEchoes("""{"values":{"en":"AQID"}}""", LocalizedData(mapOf("en" to bytes))) { binaryLocalized(it).value }
        assertEchoes(
            """{"result":"r","other":"o","direct":"AQID","optional":"/w==","list":["AQID",""],"map":{"a":"AQID"},"nullable_map":{"a":"AQID","b":null},"lists":{"a":["AQID"]},"patch":"AQID","patch_list":["AQID"],"localized":{"values":{"en":"AQID"}}}""",
            binaries(),
        ) {
            binaries(it).value
        }
        assertEchoes<BinaryPayload>(
            """{"previews":["AQID"],"data":"AQID","kind":"one"}""",
            BinaryPayload.One(listOf(bytes), bytes),
        ) {
            binaryPayload(it).value
        }
        assertEchoes<BinaryPayload>(
            """{"previews":[],"data":["AQID"],"kind":"many"}""",
            BinaryPayload.Many(emptyList(), listOf(bytes)),
        ) {
            binaryPayload(it).value
        }
    }

    @Test
    fun timesAlwaysHaveSeconds() {
        assertEchoes(""""09:00:00"""", LocalTime(9, 0)) { time(it).value }
        assertEchoes("""["09:00:00","03:04:05"]""", listOf(LocalTime(9, 0), LocalTime(3, 4, 5))) { timeList(it).value }
        assertEchoes("""{"a":"09:00:00"}""", mapOf("a" to LocalTime(9, 0))) { timeMap(it).value }
        assertEchoes("""{"time":"09:00:00"}""", Values(time = LocalTime(9, 0))) { values(it).value }
        assertEquals(LocalTime(9, 0), Json.decodeFromString<Values>("""{"time":"09:00"}""").time)
    }

    @Test
    fun integersHave64Bits() {
        assertEchoes("""5000000000""", 5_000_000_000) { int(it).value }
        assertEchoes("""-9223372036854775808""", Long.MIN_VALUE) { int(it).value }
        assertEchoes(
            """[5000000000,9223372036854775807]""",
            listOf(5_000_000_000, Long.MAX_VALUE),
        ) { intList(it).value }
        assertEchoes("""{"a":5000000000}""", mapOf("a" to 5_000_000_000)) { intMap(it).value }
        assertEchoes("""5000000000""", Level.High) { level(it).value }
        assertEchoes("""[1,5000000000]""", listOf(Level.Low, Level.High)) { levelList(it).value }
        assertEquals(
            """{"int":5000000000,"level":5000000000}""",
            Json.encodeToString(Values(int = 5_000_000_000, level = Level.High)),
        )
    }

    private fun binaries() =
        Binaries(
            result = "r",
            other = "o",
            direct = byteArrayOf(1, 2, 3),
            optional = byteArrayOf(-1),
            list = listOf(byteArrayOf(1, 2, 3), byteArrayOf()),
            map = mapOf("a" to byteArrayOf(1, 2, 3)),
            nullableMap = mapOf("a" to byteArrayOf(1, 2, 3), "b" to null),
            lists = mapOf("a" to listOf(byteArrayOf(1, 2, 3))),
            patch = PatchableValue.Modified(byteArrayOf(1, 2, 3)),
            patchList = PatchableValue.Modified(listOf(byteArrayOf(1, 2, 3))),
            localized = LocalizedData(mapOf("en" to byteArrayOf(1, 2, 3))),
        )

    @Test
    fun modelsWithEqualBinaryDataAreEqual() {
        val model = binaries()
        assertEquals(model, model.copy())
        assertEquals(binaries(), model)
        assertEquals(binaries().hashCode(), model.hashCode())
        for (different in listOf(
            model.copy(result = "x"),
            model.copy(other = "x"),
            model.copy(direct = byteArrayOf(1)),
            model.copy(optional = null),
            model.copy(list = listOf(byteArrayOf(1, 2, 3), byteArrayOf(1))),
            model.copy(map = mapOf("b" to byteArrayOf(1, 2, 3))),
            model.copy(nullableMap = mapOf("a" to byteArrayOf(1, 2, 3), "c" to null)),
            model.copy(lists = mapOf("a" to listOf(byteArrayOf(1)))),
            model.copy(patch = PatchableValue.Modified(byteArrayOf(1))),
            model.copy(patchList = PatchableValue.Unmodified),
            model.copy(localized = LocalizedData(mapOf("en" to byteArrayOf(1)))),
        )) {
            assertNotEquals(model, different)
        }
    }

    /** Binary data as a list of its bytes, which `==` compares by content. */
    private fun content(value: Any?): Any? =
        when (value) {
            is ByteArray -> value.toList()
            is List<*> -> value.map(::content)
            is Map<*, *> -> value.mapValues { content(it.value) }
            is LocalizedData<*> -> content(value.values)
            else -> value
        }

    /** Sends the value, and checks the JSON on the wire and the value read from it. */
    private fun <T> assertEchoes(
        json: String,
        value: T,
        call: suspend WireBodiesApiService.(T) -> T,
    ) = runBlocking {
        val answer = service.call(value)
        assertEquals(json, received)
        assertEquals(content(value), content(answer))
    }
}
