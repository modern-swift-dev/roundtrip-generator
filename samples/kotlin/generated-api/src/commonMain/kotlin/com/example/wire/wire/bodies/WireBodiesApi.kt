// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.wire.wire.bodies

import com.example.api.ApiOperationResult
import com.example.api.ApiResponse
import com.example.api.ApiResponseType
import com.example.api.ByteArrayBase64Serializer
import com.example.api.LocalTimeSerializer
import com.example.api.LocalizedData
import com.example.api.RestClient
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
import com.rickclephas.kmp.nativecoroutines.NativeCoroutines
import kotlinx.datetime.LocalDate
import kotlinx.datetime.LocalTime
import kotlinx.serialization.builtins.ListSerializer
import kotlinx.serialization.builtins.MapSerializer
import kotlinx.serialization.builtins.nullable
import kotlinx.serialization.serializer
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName
import kotlin.time.Instant

@ObjCName("WireWireBodiesApi")
interface WireBodiesApi {
    @NativeCoroutines
    suspend fun string(request: StringOperation.Request): ApiOperationResult<String>

    @NativeCoroutines
    suspend fun stringList(request: StringListOperation.Request): ApiOperationResult<List<String>>

    @NativeCoroutines
    suspend fun stringMap(request: StringMapOperation.Request): ApiOperationResult<Map<String, String>>

    @NativeCoroutines
    suspend fun uuid(request: UuidOperation.Request): ApiOperationResult<String>

    @NativeCoroutines
    suspend fun uuidList(request: UuidListOperation.Request): ApiOperationResult<List<String>>

    @NativeCoroutines
    suspend fun uuidMap(request: UuidMapOperation.Request): ApiOperationResult<Map<String, String>>

    @NativeCoroutines
    suspend fun url(request: UrlOperation.Request): ApiOperationResult<String>

    @NativeCoroutines
    suspend fun urlList(request: UrlListOperation.Request): ApiOperationResult<List<String>>

    @NativeCoroutines
    suspend fun urlMap(request: UrlMapOperation.Request): ApiOperationResult<Map<String, String>>

    @NativeCoroutines
    suspend fun binary(request: BinaryOperation.Request): ApiOperationResult<ByteArray>

    @NativeCoroutines
    suspend fun binaryList(request: BinaryListOperation.Request): ApiOperationResult<List<ByteArray>>

    @NativeCoroutines
    suspend fun binaryMap(request: BinaryMapOperation.Request): ApiOperationResult<Map<String, ByteArray>>

    @NativeCoroutines
    suspend fun instant(request: InstantOperation.Request): ApiOperationResult<Instant>

    @NativeCoroutines
    suspend fun instantList(request: InstantListOperation.Request): ApiOperationResult<List<Instant>>

    @NativeCoroutines
    suspend fun instantMap(request: InstantMapOperation.Request): ApiOperationResult<Map<String, Instant>>

    @NativeCoroutines
    suspend fun day(request: DayOperation.Request): ApiOperationResult<LocalDate>

    @NativeCoroutines
    suspend fun dayList(request: DayListOperation.Request): ApiOperationResult<List<LocalDate>>

    @NativeCoroutines
    suspend fun dayMap(request: DayMapOperation.Request): ApiOperationResult<Map<String, LocalDate>>

    @NativeCoroutines
    suspend fun time(request: TimeOperation.Request): ApiOperationResult<LocalTime>

    @NativeCoroutines
    suspend fun timeList(request: TimeListOperation.Request): ApiOperationResult<List<LocalTime>>

    @NativeCoroutines
    suspend fun timeMap(request: TimeMapOperation.Request): ApiOperationResult<Map<String, LocalTime>>

    @NativeCoroutines
    suspend fun int(request: IntOperation.Request): ApiOperationResult<Long>

    @NativeCoroutines
    suspend fun intList(request: IntListOperation.Request): ApiOperationResult<List<Long>>

    @NativeCoroutines
    suspend fun intMap(request: IntMapOperation.Request): ApiOperationResult<Map<String, Long>>

    @NativeCoroutines
    suspend fun double(request: DoubleOperation.Request): ApiOperationResult<Double>

    @NativeCoroutines
    suspend fun doubleList(request: DoubleListOperation.Request): ApiOperationResult<List<Double>>

    @NativeCoroutines
    suspend fun doubleMap(request: DoubleMapOperation.Request): ApiOperationResult<Map<String, Double>>

    @NativeCoroutines
    suspend fun uint(request: UintOperation.Request): ApiOperationResult<ULong>

    @NativeCoroutines
    suspend fun uintList(request: UintListOperation.Request): ApiOperationResult<List<ULong>>

    @NativeCoroutines
    suspend fun uintMap(request: UintMapOperation.Request): ApiOperationResult<Map<String, ULong>>

    @NativeCoroutines
    suspend fun uint64(request: Uint64Operation.Request): ApiOperationResult<ULong>

    @NativeCoroutines
    suspend fun uint64List(request: Uint64ListOperation.Request): ApiOperationResult<List<ULong>>

    @NativeCoroutines
    suspend fun uint64Map(request: Uint64MapOperation.Request): ApiOperationResult<Map<String, ULong>>

    @NativeCoroutines
    suspend fun level(request: LevelOperation.Request): ApiOperationResult<Level>

    @NativeCoroutines
    suspend fun levelList(request: LevelListOperation.Request): ApiOperationResult<List<Level>>

    @NativeCoroutines
    suspend fun levelMap(request: LevelMapOperation.Request): ApiOperationResult<Map<String, Level>>

    @NativeCoroutines
    suspend fun binaryNullableMap(
        request: BinaryNullableMapOperation.Request,
    ): ApiOperationResult<Map<String, ByteArray?>>

    @NativeCoroutines
    suspend fun binaryLists(request: BinaryListsOperation.Request): ApiOperationResult<Map<String, List<ByteArray>>>

    @NativeCoroutines
    suspend fun binaryLocalized(
        request: BinaryLocalizedOperation.Request,
    ): ApiOperationResult<LocalizedData<ByteArray>>

    @NativeCoroutines
    suspend fun binaries(request: BinariesOperation.Request): ApiOperationResult<Binaries>

    @NativeCoroutines
    suspend fun binaryPayload(request: BinaryPayloadOperation.Request): ApiOperationResult<BinaryPayload>

    @NativeCoroutines
    suspend fun values(request: ValuesOperation.Request): ApiOperationResult<Values>

    @NativeCoroutines
    suspend fun shape(request: ShapeOperation.Request): ApiOperationResult<Shape>

    @NativeCoroutines
    suspend fun names(request: NamesOperation.Request): ApiOperationResult<Names>

    @NativeCoroutines
    suspend fun presence(request: PresenceOperation.Request): ApiOperationResult<Presence>

    @NativeCoroutines
    suspend fun namedShape(request: NamedShapeOperation.Request): ApiOperationResult<NamedShape>

    @NativeCoroutines
    suspend fun members(request: MembersOperation.Request): ApiOperationResult<Members>

    @NativeCoroutines
    suspend fun tag(request: TagOperation.Request): ApiOperationResult<Tag>

    @NativeCoroutines
    suspend fun openFigure(request: OpenFigureOperation.Request): ApiOperationResult<OpenFigure>

    @NativeCoroutines
    suspend fun closedFigure(request: ClosedFigureOperation.Request): ApiOperationResult<ClosedFigure>
}


@ObjCName("WireWireBodiesApiService")
class WireBodiesApiService(
    private val client: RestClient,
) : WireBodiesApi {
    override suspend fun string(request: StringOperation.Request): ApiOperationResult<String> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<String>(typeName = "String", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun stringList(request: StringListOperation.Request): ApiOperationResult<List<String>> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<List<String>>(typeName = "List<String>", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun stringMap(request: StringMapOperation.Request): ApiOperationResult<Map<String, String>> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<Map<String, String>>(typeName = "Map<String, String>", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun uuid(request: UuidOperation.Request): ApiOperationResult<String> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<String>(typeName = "String", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun uuidList(request: UuidListOperation.Request): ApiOperationResult<List<String>> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<List<String>>(typeName = "List<String>", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun uuidMap(request: UuidMapOperation.Request): ApiOperationResult<Map<String, String>> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<Map<String, String>>(typeName = "Map<String, String>", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun url(request: UrlOperation.Request): ApiOperationResult<String> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<String>(typeName = "String", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun urlList(request: UrlListOperation.Request): ApiOperationResult<List<String>> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<List<String>>(typeName = "List<String>", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun urlMap(request: UrlMapOperation.Request): ApiOperationResult<Map<String, String>> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<Map<String, String>>(typeName = "Map<String, String>", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun binary(request: BinaryOperation.Request): ApiOperationResult<ByteArray> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<ByteArray>(typeName = "ByteArray", mimeType = "application/json", serializer = ByteArrayBase64Serializer),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun binaryList(request: BinaryListOperation.Request): ApiOperationResult<List<ByteArray>> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<List<ByteArray>>(typeName = "List<ByteArray>", mimeType = "application/json", serializer = ListSerializer(ByteArrayBase64Serializer)),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun binaryMap(request: BinaryMapOperation.Request): ApiOperationResult<Map<String, ByteArray>> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<Map<String, ByteArray>>(typeName = "Map<String, ByteArray>", mimeType = "application/json", serializer = MapSerializer(serializer<String>(), ByteArrayBase64Serializer)),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun instant(request: InstantOperation.Request): ApiOperationResult<Instant> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<Instant>(typeName = "Instant", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun instantList(request: InstantListOperation.Request): ApiOperationResult<List<Instant>> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<List<Instant>>(typeName = "List<Instant>", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun instantMap(request: InstantMapOperation.Request): ApiOperationResult<Map<String, Instant>> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<Map<String, Instant>>(typeName = "Map<String, Instant>", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun day(request: DayOperation.Request): ApiOperationResult<LocalDate> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<LocalDate>(typeName = "LocalDate", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun dayList(request: DayListOperation.Request): ApiOperationResult<List<LocalDate>> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<List<LocalDate>>(typeName = "List<LocalDate>", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun dayMap(request: DayMapOperation.Request): ApiOperationResult<Map<String, LocalDate>> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<Map<String, LocalDate>>(typeName = "Map<String, LocalDate>", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun time(request: TimeOperation.Request): ApiOperationResult<LocalTime> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<LocalTime>(typeName = "LocalTime", mimeType = "application/json", serializer = LocalTimeSerializer),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun timeList(request: TimeListOperation.Request): ApiOperationResult<List<LocalTime>> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<List<LocalTime>>(typeName = "List<LocalTime>", mimeType = "application/json", serializer = ListSerializer(LocalTimeSerializer)),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun timeMap(request: TimeMapOperation.Request): ApiOperationResult<Map<String, LocalTime>> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<Map<String, LocalTime>>(typeName = "Map<String, LocalTime>", mimeType = "application/json", serializer = MapSerializer(serializer<String>(), LocalTimeSerializer)),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun int(request: IntOperation.Request): ApiOperationResult<Long> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<Long>(typeName = "Long", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun intList(request: IntListOperation.Request): ApiOperationResult<List<Long>> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<List<Long>>(typeName = "List<Long>", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun intMap(request: IntMapOperation.Request): ApiOperationResult<Map<String, Long>> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<Map<String, Long>>(typeName = "Map<String, Long>", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun double(request: DoubleOperation.Request): ApiOperationResult<Double> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<Double>(typeName = "Double", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun doubleList(request: DoubleListOperation.Request): ApiOperationResult<List<Double>> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<List<Double>>(typeName = "List<Double>", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun doubleMap(request: DoubleMapOperation.Request): ApiOperationResult<Map<String, Double>> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<Map<String, Double>>(typeName = "Map<String, Double>", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun uint(request: UintOperation.Request): ApiOperationResult<ULong> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<ULong>(typeName = "ULong", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun uintList(request: UintListOperation.Request): ApiOperationResult<List<ULong>> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<List<ULong>>(typeName = "List<ULong>", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun uintMap(request: UintMapOperation.Request): ApiOperationResult<Map<String, ULong>> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<Map<String, ULong>>(typeName = "Map<String, ULong>", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun uint64(request: Uint64Operation.Request): ApiOperationResult<ULong> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<ULong>(typeName = "ULong", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun uint64List(request: Uint64ListOperation.Request): ApiOperationResult<List<ULong>> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<List<ULong>>(typeName = "List<ULong>", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun uint64Map(request: Uint64MapOperation.Request): ApiOperationResult<Map<String, ULong>> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<Map<String, ULong>>(typeName = "Map<String, ULong>", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun level(request: LevelOperation.Request): ApiOperationResult<Level> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<Level>(typeName = "Level", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun levelList(request: LevelListOperation.Request): ApiOperationResult<List<Level>> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<List<Level>>(typeName = "List<Level>", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun levelMap(request: LevelMapOperation.Request): ApiOperationResult<Map<String, Level>> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<Map<String, Level>>(typeName = "Map<String, Level>", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun binaryNullableMap(
        request: BinaryNullableMapOperation.Request,
    ): ApiOperationResult<Map<String, ByteArray?>> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<Map<String, ByteArray?>>(typeName = "Map<String, ByteArray?>", mimeType = "application/json", serializer = MapSerializer(serializer<String>(), ByteArrayBase64Serializer.nullable)),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun binaryLists(request: BinaryListsOperation.Request): ApiOperationResult<Map<String, List<ByteArray>>> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<Map<String, List<ByteArray>>>(typeName = "Map<String, List<ByteArray>>", mimeType = "application/json", serializer = MapSerializer(serializer<String>(), ListSerializer(ByteArrayBase64Serializer))),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun binaryLocalized(
        request: BinaryLocalizedOperation.Request,
    ): ApiOperationResult<LocalizedData<ByteArray>> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<LocalizedData<ByteArray>>(typeName = "LocalizedData<ByteArray>", mimeType = "application/json", serializer = LocalizedData.serializer(ByteArrayBase64Serializer)),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun binaries(request: BinariesOperation.Request): ApiOperationResult<Binaries> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<Binaries>(typeName = "Binaries", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun binaryPayload(request: BinaryPayloadOperation.Request): ApiOperationResult<BinaryPayload> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<BinaryPayload>(typeName = "BinaryPayload", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun values(request: ValuesOperation.Request): ApiOperationResult<Values> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<Values>(typeName = "Values", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun shape(request: ShapeOperation.Request): ApiOperationResult<Shape> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<Shape>(typeName = "Shape", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun names(request: NamesOperation.Request): ApiOperationResult<Names> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<Names>(typeName = "Names", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun presence(request: PresenceOperation.Request): ApiOperationResult<Presence> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<Presence>(typeName = "Presence", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun namedShape(request: NamedShapeOperation.Request): ApiOperationResult<NamedShape> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<NamedShape>(typeName = "NamedShape", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun members(request: MembersOperation.Request): ApiOperationResult<Members> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<Members>(typeName = "Members", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun tag(request: TagOperation.Request): ApiOperationResult<Tag> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<Tag>(typeName = "Tag", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun openFigure(request: OpenFigureOperation.Request): ApiOperationResult<OpenFigure> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<OpenFigure>(typeName = "OpenFigure", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun closedFigure(request: ClosedFigureOperation.Request): ApiOperationResult<ClosedFigure> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<ClosedFigure>(typeName = "ClosedFigure", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }
}
