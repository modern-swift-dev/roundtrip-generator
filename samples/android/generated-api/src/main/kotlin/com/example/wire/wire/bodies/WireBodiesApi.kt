// Generated code. Do not edit. Generator: KotlinAndroidApiGenerator.
package com.example.wire.wire.bodies

import com.example.api.ApiOperationResult
import com.example.api.ApiRequest
import com.example.api.ApiRequestConvertible
import com.example.api.ApiRequestPath
import com.example.api.ApiResponse
import com.example.api.ApiResponseType
import com.example.api.ByteArrayBase64Serializer
import com.example.api.LocalTimeSerializer
import com.example.api.LocalizedData
import com.example.api.RestClient
import com.example.api.apiBodySerializer
import com.example.api.apiContentEquals
import com.example.api.apiContentHashCode
import com.example.wire.wire.bodies.models.Binaries
import com.example.wire.wire.bodies.models.BinaryPayload
import com.example.wire.wire.bodies.models.ClosedFigure
import com.example.wire.wire.bodies.models.Level
import com.example.wire.wire.bodies.models.Members
import com.example.wire.wire.bodies.models.NamedShape
import com.example.wire.wire.bodies.models.Names
import com.example.wire.wire.bodies.models.OpenFigure
import com.example.wire.wire.bodies.models.Presence
import com.example.wire.wire.bodies.models.Shape
import com.example.wire.wire.bodies.models.Tag
import com.example.wire.wire.bodies.models.Values
import kotlinx.datetime.LocalDate
import kotlinx.datetime.LocalTime
import kotlinx.serialization.builtins.ListSerializer
import kotlinx.serialization.builtins.MapSerializer
import kotlinx.serialization.builtins.nullable
import kotlinx.serialization.serializer
import kotlin.time.Instant

interface WireBodiesApi {
    suspend fun string(
        body: String,
    ): ApiOperationResult<String>

    suspend fun stringList(
        body: List<String>,
    ): ApiOperationResult<List<String>>

    suspend fun stringMap(
        body: Map<String, String>,
    ): ApiOperationResult<Map<String, String>>

    suspend fun uuid(
        body: String,
    ): ApiOperationResult<String>

    suspend fun uuidList(
        body: List<String>,
    ): ApiOperationResult<List<String>>

    suspend fun uuidMap(
        body: Map<String, String>,
    ): ApiOperationResult<Map<String, String>>

    suspend fun url(
        body: String,
    ): ApiOperationResult<String>

    suspend fun urlList(
        body: List<String>,
    ): ApiOperationResult<List<String>>

    suspend fun urlMap(
        body: Map<String, String>,
    ): ApiOperationResult<Map<String, String>>

    suspend fun binary(
        body: ByteArray,
    ): ApiOperationResult<ByteArray>

    suspend fun binaryList(
        body: List<ByteArray>,
    ): ApiOperationResult<List<ByteArray>>

    suspend fun binaryMap(
        body: Map<String, ByteArray>,
    ): ApiOperationResult<Map<String, ByteArray>>

    suspend fun instant(
        body: Instant,
    ): ApiOperationResult<Instant>

    suspend fun instantList(
        body: List<Instant>,
    ): ApiOperationResult<List<Instant>>

    suspend fun instantMap(
        body: Map<String, Instant>,
    ): ApiOperationResult<Map<String, Instant>>

    suspend fun day(
        body: LocalDate,
    ): ApiOperationResult<LocalDate>

    suspend fun dayList(
        body: List<LocalDate>,
    ): ApiOperationResult<List<LocalDate>>

    suspend fun dayMap(
        body: Map<String, LocalDate>,
    ): ApiOperationResult<Map<String, LocalDate>>

    suspend fun time(
        body: LocalTime,
    ): ApiOperationResult<LocalTime>

    suspend fun timeList(
        body: List<LocalTime>,
    ): ApiOperationResult<List<LocalTime>>

    suspend fun timeMap(
        body: Map<String, LocalTime>,
    ): ApiOperationResult<Map<String, LocalTime>>

    suspend fun int(
        body: Long,
    ): ApiOperationResult<Long>

    suspend fun intList(
        body: List<Long>,
    ): ApiOperationResult<List<Long>>

    suspend fun intMap(
        body: Map<String, Long>,
    ): ApiOperationResult<Map<String, Long>>

    suspend fun double(
        body: Double,
    ): ApiOperationResult<Double>

    suspend fun doubleList(
        body: List<Double>,
    ): ApiOperationResult<List<Double>>

    suspend fun doubleMap(
        body: Map<String, Double>,
    ): ApiOperationResult<Map<String, Double>>

    suspend fun uint(
        body: ULong,
    ): ApiOperationResult<ULong>

    suspend fun uintList(
        body: List<ULong>,
    ): ApiOperationResult<List<ULong>>

    suspend fun uintMap(
        body: Map<String, ULong>,
    ): ApiOperationResult<Map<String, ULong>>

    suspend fun uint64(
        body: ULong,
    ): ApiOperationResult<ULong>

    suspend fun uint64List(
        body: List<ULong>,
    ): ApiOperationResult<List<ULong>>

    suspend fun uint64Map(
        body: Map<String, ULong>,
    ): ApiOperationResult<Map<String, ULong>>

    suspend fun level(
        body: Level,
    ): ApiOperationResult<Level>

    suspend fun levelList(
        body: List<Level>,
    ): ApiOperationResult<List<Level>>

    suspend fun levelMap(
        body: Map<String, Level>,
    ): ApiOperationResult<Map<String, Level>>

    suspend fun binaryNullableMap(
        body: Map<String, ByteArray?>,
    ): ApiOperationResult<Map<String, ByteArray?>>

    suspend fun binaryLists(
        body: Map<String, List<ByteArray>>,
    ): ApiOperationResult<Map<String, List<ByteArray>>>

    suspend fun binaryLocalized(
        body: LocalizedData<ByteArray>,
    ): ApiOperationResult<LocalizedData<ByteArray>>

    suspend fun binaries(
        body: Binaries,
    ): ApiOperationResult<Binaries>

    suspend fun binaryPayload(
        body: BinaryPayload,
    ): ApiOperationResult<BinaryPayload>

    suspend fun values(
        body: Values,
    ): ApiOperationResult<Values>

    suspend fun shape(
        body: Shape,
    ): ApiOperationResult<Shape>

    suspend fun names(
        body: Names,
    ): ApiOperationResult<Names>

    suspend fun presence(
        body: Presence,
    ): ApiOperationResult<Presence>

    suspend fun namedShape(
        body: NamedShape,
    ): ApiOperationResult<NamedShape>

    suspend fun members(
        body: Members,
    ): ApiOperationResult<Members>

    suspend fun tag(
        body: Tag,
    ): ApiOperationResult<Tag>

    suspend fun openFigure(
        body: OpenFigure,
    ): ApiOperationResult<OpenFigure>

    suspend fun closedFigure(
        body: ClosedFigure,
    ): ApiOperationResult<ClosedFigure>
}


class WireBodiesApiService(
    private val client: RestClient,
) : WireBodiesApi {
    override suspend fun string(
        body: String,
    ): ApiOperationResult<String> {
        val request = StringOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<String>(typeName = "String", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun stringList(
        body: List<String>,
    ): ApiOperationResult<List<String>> {
        val request = StringListOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<List<String>>(typeName = "List<String>", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun stringMap(
        body: Map<String, String>,
    ): ApiOperationResult<Map<String, String>> {
        val request = StringMapOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<Map<String, String>>(typeName = "Map<String, String>", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun uuid(
        body: String,
    ): ApiOperationResult<String> {
        val request = UuidOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<String>(typeName = "String", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun uuidList(
        body: List<String>,
    ): ApiOperationResult<List<String>> {
        val request = UuidListOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<List<String>>(typeName = "List<String>", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun uuidMap(
        body: Map<String, String>,
    ): ApiOperationResult<Map<String, String>> {
        val request = UuidMapOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<Map<String, String>>(typeName = "Map<String, String>", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun url(
        body: String,
    ): ApiOperationResult<String> {
        val request = UrlOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<String>(typeName = "String", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun urlList(
        body: List<String>,
    ): ApiOperationResult<List<String>> {
        val request = UrlListOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<List<String>>(typeName = "List<String>", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun urlMap(
        body: Map<String, String>,
    ): ApiOperationResult<Map<String, String>> {
        val request = UrlMapOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<Map<String, String>>(typeName = "Map<String, String>", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun binary(
        body: ByteArray,
    ): ApiOperationResult<ByteArray> {
        val request = BinaryOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<ByteArray>(typeName = "ByteArray", mimeType = "application/json", serializer = ByteArrayBase64Serializer),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun binaryList(
        body: List<ByteArray>,
    ): ApiOperationResult<List<ByteArray>> {
        val request = BinaryListOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<List<ByteArray>>(typeName = "List<ByteArray>", mimeType = "application/json", serializer = ListSerializer(ByteArrayBase64Serializer)),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun binaryMap(
        body: Map<String, ByteArray>,
    ): ApiOperationResult<Map<String, ByteArray>> {
        val request = BinaryMapOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<Map<String, ByteArray>>(typeName = "Map<String, ByteArray>", mimeType = "application/json", serializer = MapSerializer(serializer<String>(), ByteArrayBase64Serializer)),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun instant(
        body: Instant,
    ): ApiOperationResult<Instant> {
        val request = InstantOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<Instant>(typeName = "Instant", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun instantList(
        body: List<Instant>,
    ): ApiOperationResult<List<Instant>> {
        val request = InstantListOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<List<Instant>>(typeName = "List<Instant>", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun instantMap(
        body: Map<String, Instant>,
    ): ApiOperationResult<Map<String, Instant>> {
        val request = InstantMapOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<Map<String, Instant>>(typeName = "Map<String, Instant>", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun day(
        body: LocalDate,
    ): ApiOperationResult<LocalDate> {
        val request = DayOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<LocalDate>(typeName = "LocalDate", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun dayList(
        body: List<LocalDate>,
    ): ApiOperationResult<List<LocalDate>> {
        val request = DayListOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<List<LocalDate>>(typeName = "List<LocalDate>", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun dayMap(
        body: Map<String, LocalDate>,
    ): ApiOperationResult<Map<String, LocalDate>> {
        val request = DayMapOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<Map<String, LocalDate>>(typeName = "Map<String, LocalDate>", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun time(
        body: LocalTime,
    ): ApiOperationResult<LocalTime> {
        val request = TimeOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<LocalTime>(typeName = "LocalTime", mimeType = "application/json", serializer = LocalTimeSerializer),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun timeList(
        body: List<LocalTime>,
    ): ApiOperationResult<List<LocalTime>> {
        val request = TimeListOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<List<LocalTime>>(typeName = "List<LocalTime>", mimeType = "application/json", serializer = ListSerializer(LocalTimeSerializer)),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun timeMap(
        body: Map<String, LocalTime>,
    ): ApiOperationResult<Map<String, LocalTime>> {
        val request = TimeMapOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<Map<String, LocalTime>>(typeName = "Map<String, LocalTime>", mimeType = "application/json", serializer = MapSerializer(serializer<String>(), LocalTimeSerializer)),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun int(
        body: Long,
    ): ApiOperationResult<Long> {
        val request = IntOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<Long>(typeName = "Long", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun intList(
        body: List<Long>,
    ): ApiOperationResult<List<Long>> {
        val request = IntListOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<List<Long>>(typeName = "List<Long>", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun intMap(
        body: Map<String, Long>,
    ): ApiOperationResult<Map<String, Long>> {
        val request = IntMapOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<Map<String, Long>>(typeName = "Map<String, Long>", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun double(
        body: Double,
    ): ApiOperationResult<Double> {
        val request = DoubleOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<Double>(typeName = "Double", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun doubleList(
        body: List<Double>,
    ): ApiOperationResult<List<Double>> {
        val request = DoubleListOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<List<Double>>(typeName = "List<Double>", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun doubleMap(
        body: Map<String, Double>,
    ): ApiOperationResult<Map<String, Double>> {
        val request = DoubleMapOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<Map<String, Double>>(typeName = "Map<String, Double>", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun uint(
        body: ULong,
    ): ApiOperationResult<ULong> {
        val request = UintOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<ULong>(typeName = "ULong", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun uintList(
        body: List<ULong>,
    ): ApiOperationResult<List<ULong>> {
        val request = UintListOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<List<ULong>>(typeName = "List<ULong>", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun uintMap(
        body: Map<String, ULong>,
    ): ApiOperationResult<Map<String, ULong>> {
        val request = UintMapOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<Map<String, ULong>>(typeName = "Map<String, ULong>", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun uint64(
        body: ULong,
    ): ApiOperationResult<ULong> {
        val request = Uint64Operation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<ULong>(typeName = "ULong", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun uint64List(
        body: List<ULong>,
    ): ApiOperationResult<List<ULong>> {
        val request = Uint64ListOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<List<ULong>>(typeName = "List<ULong>", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun uint64Map(
        body: Map<String, ULong>,
    ): ApiOperationResult<Map<String, ULong>> {
        val request = Uint64MapOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<Map<String, ULong>>(typeName = "Map<String, ULong>", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun level(
        body: Level,
    ): ApiOperationResult<Level> {
        val request = LevelOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<Level>(typeName = "Level", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun levelList(
        body: List<Level>,
    ): ApiOperationResult<List<Level>> {
        val request = LevelListOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<List<Level>>(typeName = "List<Level>", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun levelMap(
        body: Map<String, Level>,
    ): ApiOperationResult<Map<String, Level>> {
        val request = LevelMapOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<Map<String, Level>>(typeName = "Map<String, Level>", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun binaryNullableMap(
        body: Map<String, ByteArray?>,
    ): ApiOperationResult<Map<String, ByteArray?>> {
        val request = BinaryNullableMapOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<Map<String, ByteArray?>>(typeName = "Map<String, ByteArray?>", mimeType = "application/json", serializer = MapSerializer(serializer<String>(), ByteArrayBase64Serializer.nullable)),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun binaryLists(
        body: Map<String, List<ByteArray>>,
    ): ApiOperationResult<Map<String, List<ByteArray>>> {
        val request = BinaryListsOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<Map<String, List<ByteArray>>>(typeName = "Map<String, List<ByteArray>>", mimeType = "application/json", serializer = MapSerializer(serializer<String>(), ListSerializer(ByteArrayBase64Serializer))),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun binaryLocalized(
        body: LocalizedData<ByteArray>,
    ): ApiOperationResult<LocalizedData<ByteArray>> {
        val request = BinaryLocalizedOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<LocalizedData<ByteArray>>(typeName = "LocalizedData<ByteArray>", mimeType = "application/json", serializer = LocalizedData.serializer(ByteArrayBase64Serializer)),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun binaries(
        body: Binaries,
    ): ApiOperationResult<Binaries> {
        val request = BinariesOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<Binaries>(typeName = "Binaries", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun binaryPayload(
        body: BinaryPayload,
    ): ApiOperationResult<BinaryPayload> {
        val request = BinaryPayloadOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<BinaryPayload>(typeName = "BinaryPayload", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun values(
        body: Values,
    ): ApiOperationResult<Values> {
        val request = ValuesOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<Values>(typeName = "Values", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun shape(
        body: Shape,
    ): ApiOperationResult<Shape> {
        val request = ShapeOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<Shape>(typeName = "Shape", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun names(
        body: Names,
    ): ApiOperationResult<Names> {
        val request = NamesOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<Names>(typeName = "Names", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun presence(
        body: Presence,
    ): ApiOperationResult<Presence> {
        val request = PresenceOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<Presence>(typeName = "Presence", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun namedShape(
        body: NamedShape,
    ): ApiOperationResult<NamedShape> {
        val request = NamedShapeOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<NamedShape>(typeName = "NamedShape", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun members(
        body: Members,
    ): ApiOperationResult<Members> {
        val request = MembersOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<Members>(typeName = "Members", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun tag(
        body: Tag,
    ): ApiOperationResult<Tag> {
        val request = TagOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<Tag>(typeName = "Tag", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun openFigure(
        body: OpenFigure,
    ): ApiOperationResult<OpenFigure> {
        val request = OpenFigureOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<OpenFigure>(typeName = "OpenFigure", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun closedFigure(
        body: ClosedFigure,
    ): ApiOperationResult<ClosedFigure> {
        val request = ClosedFigureOperation.Request(body = body)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<ClosedFigure>(typeName = "ClosedFigure", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }
}
