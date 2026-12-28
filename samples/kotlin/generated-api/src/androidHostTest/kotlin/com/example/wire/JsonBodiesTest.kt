package com.example.wire

import com.example.api.Identifiable
import com.example.api.KtorRestClient
import com.example.api.LocalizedData
import com.example.api.PatchableValue
import com.example.wire.wire.bodies.BinariesOperation
import com.example.wire.wire.bodies.BinaryListOperation
import com.example.wire.wire.bodies.BinaryListsOperation
import com.example.wire.wire.bodies.BinaryLocalizedOperation
import com.example.wire.wire.bodies.BinaryMapOperation
import com.example.wire.wire.bodies.BinaryNullableMapOperation
import com.example.wire.wire.bodies.BinaryOperation
import com.example.wire.wire.bodies.BinaryPayloadOperation
import com.example.wire.wire.bodies.ClosedFigureOperation
import com.example.wire.wire.bodies.IntListOperation
import com.example.wire.wire.bodies.IntMapOperation
import com.example.wire.wire.bodies.IntOperation
import com.example.wire.wire.bodies.LevelListOperation
import com.example.wire.wire.bodies.LevelOperation
import com.example.wire.wire.bodies.MembersOperation
import com.example.wire.wire.bodies.NamedShapeOperation
import com.example.wire.wire.bodies.NamesOperation
import com.example.wire.wire.bodies.OpenFigureOperation
import com.example.wire.wire.bodies.PresenceOperation
import com.example.wire.wire.bodies.StringListOperation
import com.example.wire.wire.bodies.StringOperation
import com.example.wire.wire.bodies.TagOperation
import com.example.wire.wire.bodies.TimeListOperation
import com.example.wire.wire.bodies.TimeMapOperation
import com.example.wire.wire.bodies.TimeOperation
import com.example.wire.wire.bodies.UrlOperation
import com.example.wire.wire.bodies.UuidOperation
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
import com.example.wire.wire.bodies.models.Presence
import com.example.wire.wire.bodies.models.Square
import com.example.wire.wire.bodies.models.Tag
import com.example.wire.wire.bodies.models.Values
import io.ktor.client.HttpClient
import io.ktor.client.engine.okhttp.OkHttp
import io.ktor.http.ContentType
import io.ktor.server.application.ApplicationCallPipeline
import io.ktor.server.application.call
import io.ktor.server.cio.CIO
import io.ktor.server.engine.embeddedServer
import io.ktor.server.request.receiveText
import io.ktor.server.response.respondText
import kotlinx.coroutines.runBlocking
import kotlinx.datetime.LocalTime
import kotlinx.serialization.SerializationException
import kotlinx.serialization.json.Json
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertNotEquals

/** Compares the JSON of whole bodies. The server answers every request with the body it received. */
class JsonBodiesTest {
    @Test
    fun everyPropertyKeepsItsWireName() =
        withClient {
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
            ) { names(NamesOperation.Request(it)).value }
            assertEchoes<NamedShape>(
                """{"created_at":"a","size":{"radius":1.5},"kind":"circle"}""",
                NamedShape.Circle(createdAt = "a", payload = CircleSize(1.5)),
            ) { namedShape(NamedShapeOperation.Request(it)).value }
        }

    @Test
    fun anUnknownVariantIsEchoedUnchanged() =
        withClient {
            val json = """{"size":{"sides":[3,null,1.5,9007199254740993,{"a":true}]},"kind":"polygon","CamelKey":"x","snake_key":null}"""
            assertEchoes<NamedShape>(json, NamedShape.Garbage(Json.parseToJsonElement(json))) { namedShape(NamedShapeOperation.Request(it)).value }
        }

    @Test
    fun aMalformedVariantIsADecodingError() =
        withClient {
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
                assertFailsWith<SerializationException>(json) {
                    service.namedShape(NamedShapeOperation.Request(NamedShape.Garbage(Json.parseToJsonElement(json))))
                }
            }
        }

    @Test
    fun stringsAreJsonStrings() =
        withClient {
            assertEchoes(""""hi \"é\""""", "hi \"é\"") { string(StringOperation.Request(it)).value }
            assertEchoes(""""3f2a9c1e-0000-4000-8000-000000000001"""", "3f2a9c1e-0000-4000-8000-000000000001") { uuid(UuidOperation.Request(it)).value }
            assertEchoes(""""https://example.com/a?b=c"""", "https://example.com/a?b=c") { url(UrlOperation.Request(it)).value }
            assertEchoes("""["a",""]""", listOf("a", "")) { stringList(StringListOperation.Request(it)).value }
        }

    @Test
    fun onlyNullablePropertiesAreSentAsNull() =
        withClient {
            assertEchoes("""{"name":"a","note":null}""", Presence(name = "a")) { presence(PresenceOperation.Request(it)).value }
            assertEchoes("""{"name":"a","nick":"b","note":"c"}""", Presence(name = "a", nick = "b", note = "c")) { presence(PresenceOperation.Request(it)).value }
        }

    @Test
    fun namesThatClashWithGeneratedMembersKeepTheirWireValue() =
        withClient {
            assertEchoes(
                """{"role":"companion","first":-1,"second":1}""",
                Members(Members.Role.Companion_, Members.Side.Minus1, Members.Side._1),
            ) { members(MembersOperation.Request(it)).value }
            assertEchoes(
                """{"role":"serializer","first":1,"second":1}""",
                Members(Members.Role.Serializer_, Members.Side._1, Members.Side._1),
            ) { members(MembersOperation.Request(it)).value }
            assertEchoes<Tag>("""{"id":"a","value":{"id":1},"kind":"companion"}""", Tag.Companion_("a", Label(1))) { tag(TagOperation.Request(it)).value }
            assertEchoes<Tag>("""{"id":"b","value":{"id":2},"kind":"serializer"}""", Tag.Serializer_("b", Label(2))) { tag(TagOperation.Request(it)).value }
        }

    @Test
    fun theIdOfADynamicObjectIsItsIdentifier() {
        val tags = listOf<Identifiable<String>>(Tag.Companion_("a", Label(1)), Tag.Garbage())
        assertEquals(listOf("a", "__garbage__"), tags.map { it.id })
    }

    @Test
    fun aVariantNamedLikeATypeHoldsItsPayload() =
        withClient {
            assertEchoes<OpenFigure>(
                """{"value":{"radius":1.5},"kind":"circle"}""",
                OpenFigure.Circle(Circle(1.5)),
            ) { openFigure(OpenFigureOperation.Request(it)).value }
            assertEchoes<OpenFigure>(
                """{"value":{"side":2.5},"kind":"box"}""",
                OpenFigure.Box(Square(2.5)),
            ) { openFigure(OpenFigureOperation.Request(it)).value }
            assertEchoes<OpenFigure>(
                """{"value":[{"radius":1.5}],"kind":"square"}""",
                OpenFigure.Square(listOf(Circle(1.5))),
            ) { openFigure(OpenFigureOperation.Request(it)).value }
            assertEchoes<OpenFigure>(
                """{"value":"a","kind":"string"}""",
                OpenFigure.String("a"),
            ) { openFigure(OpenFigureOperation.Request(it)).value }
            assertEchoes<ClosedFigure>(
                """{"value":{"radius":1.5},"kind":"circle"}""",
                ClosedFigure.Circle(Circle(1.5)),
            ) { closedFigure(ClosedFigureOperation.Request(it)).value }
            assertEchoes<ClosedFigure>(
                """{"value":{"side":2.5},"kind":"box"}""",
                ClosedFigure.Box(Square(2.5)),
            ) { closedFigure(ClosedFigureOperation.Request(it)).value }
            assertEchoes<ClosedFigure>(
                """{"value":[{"radius":1.5}],"kind":"square"}""",
                ClosedFigure.Square(listOf(Circle(1.5))),
            ) { closedFigure(ClosedFigureOperation.Request(it)).value }
            assertEchoes<ClosedFigure>(
                """{"value":"a","kind":"string"}""",
                ClosedFigure.String("a"),
            ) { closedFigure(ClosedFigureOperation.Request(it)).value }
        }

    @Test
    fun binaryDataIsBase64Everywhere() =
        withClient {
            val bytes = byteArrayOf(1, 2, 3)
            assertEchoes(""""AQID"""", bytes) { binary(BinaryOperation.Request(it)).value }
            assertEchoes("""["AQID",""]""", listOf(bytes, byteArrayOf())) { binaryList(BinaryListOperation.Request(it)).value }
            assertEchoes("""{"a":"AQID"}""", mapOf("a" to bytes)) { binaryMap(BinaryMapOperation.Request(it)).value }
            assertEchoes("""{"a":"AQID","b":null}""", mapOf("a" to bytes, "b" to null)) { binaryNullableMap(BinaryNullableMapOperation.Request(it)).value }
            assertEchoes("""{"a":["AQID",""],"b":[]}""", mapOf("a" to listOf(bytes, byteArrayOf()), "b" to emptyList())) { binaryLists(BinaryListsOperation.Request(it)).value }
            assertEchoes("""{"values":{"en":"AQID"}}""", LocalizedData(mapOf("en" to bytes))) { binaryLocalized(BinaryLocalizedOperation.Request(it)).value }
            assertEchoes("""{"result":"r","other":"o","direct":"AQID","optional":"/w==","list":["AQID",""],"map":{"a":"AQID"},"nullable_map":{"a":"AQID","b":null},"lists":{"a":["AQID"]},"patch":"AQID","patch_list":["AQID"],"localized":{"values":{"en":"AQID"}}}""", binaries()) { binaries(BinariesOperation.Request(it)).value }
            assertEchoes<BinaryPayload>("""{"previews":["AQID"],"data":"AQID","kind":"one"}""", BinaryPayload.One(listOf(bytes), bytes)) { binaryPayload(BinaryPayloadOperation.Request(it)).value }
            assertEchoes<BinaryPayload>("""{"previews":[],"data":["AQID"],"kind":"many"}""", BinaryPayload.Many(emptyList(), listOf(bytes))) { binaryPayload(BinaryPayloadOperation.Request(it)).value }
        }

    @Test
    fun timesAlwaysHaveSeconds() =
        withClient {
            assertEchoes(""""09:00:00"""", LocalTime(9, 0)) { time(TimeOperation.Request(it)).value }
            assertEchoes("""["09:00:00","03:04:05"]""", listOf(LocalTime(9, 0), LocalTime(3, 4, 5))) { timeList(TimeListOperation.Request(it)).value }
            assertEchoes("""{"a":"09:00:00"}""", mapOf("a" to LocalTime(9, 0))) { timeMap(TimeMapOperation.Request(it)).value }
            assertEquals("""{"time":"09:00:00"}""", Json.encodeToString(Values(time = LocalTime(9, 0))))
            assertEquals(LocalTime(9, 0), Json.decodeFromString<Values>("""{"time":"09:00"}""").time)
        }

    @Test
    fun integersHave64Bits() =
        withClient {
            assertEchoes("""5000000000""", 5_000_000_000) { int(IntOperation.Request(it)).value }
            assertEchoes("""-9223372036854775808""", Long.MIN_VALUE) { int(IntOperation.Request(it)).value }
            assertEchoes("""[5000000000,9223372036854775807]""", listOf(5_000_000_000, Long.MAX_VALUE)) { intList(IntListOperation.Request(it)).value }
            assertEchoes("""{"a":5000000000}""", mapOf("a" to 5_000_000_000)) { intMap(IntMapOperation.Request(it)).value }
            assertEchoes("""5000000000""", Level.High) { level(LevelOperation.Request(it)).value }
            assertEchoes("""[1,5000000000]""", listOf(Level.Low, Level.High)) { levelList(LevelListOperation.Request(it)).value }
            assertEquals("""{"int":5000000000,"level":5000000000}""", Json.encodeToString(Values(int = 5_000_000_000, level = Level.High)))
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

    private inner class Client(
        val service: WireBodiesApiService,
        val received: () -> String,
    ) {
        /** Sends the value, and checks the JSON on the wire and the value read from it. */
        suspend fun <T> assertEchoes(
            json: String,
            value: T,
            call: suspend WireBodiesApiService.(T) -> T,
        ) {
            val answer = service.call(value)
            assertEquals(json, received())
            assertEquals(content(value), content(answer))
        }
    }

    private fun withClient(block: suspend Client.() -> Unit) =
        runBlocking {
            var received = ""
            val server =
                embeddedServer(CIO, port = 0) {
                    intercept(ApplicationCallPipeline.Call) {
                        received = call.receiveText()
                        call.respondText(received, ContentType.Application.Json)
                        finish()
                    }
                }.startSuspend(wait = false)
            val httpClient = HttpClient(OkHttp)
            try {
                val port =
                    server.engine
                        .resolvedConnectors()
                        .first()
                        .port
                val client =
                    KtorRestClient(
                        httpClient = httpClient,
                        baseUrlProvider = { "http://127.0.0.1:$port" },
                        apiKeyProvider = { null },
                    )
                Client(WireBodiesApiService(client)) { received }.block()
            } finally {
                httpClient.close()
                server.stopSuspend(gracePeriodMillis = 0, timeoutMillis = 1_000)
            }
        }
}
