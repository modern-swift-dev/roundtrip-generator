// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.wire.wire.bodies

import com.example.wire.GeneratedResponse
import com.example.wire.LocalizedData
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
import org.springframework.context.annotation.Fallback
import org.springframework.http.HttpStatus
import org.springframework.stereotype.Service
import org.springframework.web.server.ResponseStatusException
import kotlin.time.Instant

interface WireBodiesService {
    suspend fun string(request: WireBodiesStringRequest): GeneratedResponse<String>

    suspend fun stringList(request: WireBodiesStringListRequest): GeneratedResponse<List<String>>

    suspend fun stringMap(request: WireBodiesStringMapRequest): GeneratedResponse<Map<String, String>>

    suspend fun uuid(request: WireBodiesUuidRequest): GeneratedResponse<String>

    suspend fun uuidList(request: WireBodiesUuidListRequest): GeneratedResponse<List<String>>

    suspend fun uuidMap(request: WireBodiesUuidMapRequest): GeneratedResponse<Map<String, String>>

    suspend fun url(request: WireBodiesUrlRequest): GeneratedResponse<String>

    suspend fun urlList(request: WireBodiesUrlListRequest): GeneratedResponse<List<String>>

    suspend fun urlMap(request: WireBodiesUrlMapRequest): GeneratedResponse<Map<String, String>>

    suspend fun binary(request: WireBodiesBinaryRequest): GeneratedResponse<ByteArray>

    suspend fun binaryList(request: WireBodiesBinaryListRequest): GeneratedResponse<List<ByteArray>>

    suspend fun binaryMap(request: WireBodiesBinaryMapRequest): GeneratedResponse<Map<String, ByteArray>>

    suspend fun instant(request: WireBodiesInstantRequest): GeneratedResponse<Instant>

    suspend fun instantList(request: WireBodiesInstantListRequest): GeneratedResponse<List<Instant>>

    suspend fun instantMap(request: WireBodiesInstantMapRequest): GeneratedResponse<Map<String, Instant>>

    suspend fun day(request: WireBodiesDayRequest): GeneratedResponse<LocalDate>

    suspend fun dayList(request: WireBodiesDayListRequest): GeneratedResponse<List<LocalDate>>

    suspend fun dayMap(request: WireBodiesDayMapRequest): GeneratedResponse<Map<String, LocalDate>>

    suspend fun time(request: WireBodiesTimeRequest): GeneratedResponse<LocalTime>

    suspend fun timeList(request: WireBodiesTimeListRequest): GeneratedResponse<List<LocalTime>>

    suspend fun timeMap(request: WireBodiesTimeMapRequest): GeneratedResponse<Map<String, LocalTime>>

    suspend fun int(request: WireBodiesIntRequest): GeneratedResponse<Long>

    suspend fun intList(request: WireBodiesIntListRequest): GeneratedResponse<List<Long>>

    suspend fun intMap(request: WireBodiesIntMapRequest): GeneratedResponse<Map<String, Long>>

    suspend fun double(request: WireBodiesDoubleRequest): GeneratedResponse<Double>

    suspend fun doubleList(request: WireBodiesDoubleListRequest): GeneratedResponse<List<Double>>

    suspend fun doubleMap(request: WireBodiesDoubleMapRequest): GeneratedResponse<Map<String, Double>>

    suspend fun uint(request: WireBodiesUintRequest): GeneratedResponse<ULong>

    suspend fun uintList(request: WireBodiesUintListRequest): GeneratedResponse<List<ULong>>

    suspend fun uintMap(request: WireBodiesUintMapRequest): GeneratedResponse<Map<String, ULong>>

    suspend fun uint64(request: WireBodiesUint64Request): GeneratedResponse<ULong>

    suspend fun uint64List(request: WireBodiesUint64ListRequest): GeneratedResponse<List<ULong>>

    suspend fun uint64Map(request: WireBodiesUint64MapRequest): GeneratedResponse<Map<String, ULong>>

    suspend fun level(request: WireBodiesLevelRequest): GeneratedResponse<Level>

    suspend fun levelList(request: WireBodiesLevelListRequest): GeneratedResponse<List<Level>>

    suspend fun levelMap(request: WireBodiesLevelMapRequest): GeneratedResponse<Map<String, Level>>

    suspend fun binaryNullableMap(request: WireBodiesBinaryNullableMapRequest): GeneratedResponse<Map<String, ByteArray?>>

    suspend fun binaryLists(request: WireBodiesBinaryListsRequest): GeneratedResponse<Map<String, List<ByteArray>>>

    suspend fun binaryLocalized(request: WireBodiesBinaryLocalizedRequest): GeneratedResponse<LocalizedData<ByteArray>>

    suspend fun binaries(request: WireBodiesBinariesRequest): GeneratedResponse<Binaries>

    suspend fun binaryPayload(request: WireBodiesBinaryPayloadRequest): GeneratedResponse<BinaryPayload>

    suspend fun values(request: WireBodiesValuesRequest): GeneratedResponse<Values>

    suspend fun shape(request: WireBodiesShapeRequest): GeneratedResponse<Shape>

    suspend fun names(request: WireBodiesNamesRequest): GeneratedResponse<Names>

    suspend fun presence(request: WireBodiesPresenceRequest): GeneratedResponse<Presence>

    suspend fun namedShape(request: WireBodiesNamedShapeRequest): GeneratedResponse<NamedShape>

    suspend fun members(request: WireBodiesMembersRequest): GeneratedResponse<Members>

    suspend fun tag(request: WireBodiesTagRequest): GeneratedResponse<Tag>

    suspend fun openFigure(request: WireBodiesOpenFigureRequest): GeneratedResponse<OpenFigure>

    suspend fun closedFigure(request: WireBodiesClosedFigureRequest): GeneratedResponse<ClosedFigure>
}

@Fallback
@Service
class NotImplementedWireBodiesService : WireBodiesService {
    override suspend fun string(request: WireBodiesStringRequest): GeneratedResponse<String> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun stringList(request: WireBodiesStringListRequest): GeneratedResponse<List<String>> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun stringMap(request: WireBodiesStringMapRequest): GeneratedResponse<Map<String, String>> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun uuid(request: WireBodiesUuidRequest): GeneratedResponse<String> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun uuidList(request: WireBodiesUuidListRequest): GeneratedResponse<List<String>> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun uuidMap(request: WireBodiesUuidMapRequest): GeneratedResponse<Map<String, String>> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun url(request: WireBodiesUrlRequest): GeneratedResponse<String> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun urlList(request: WireBodiesUrlListRequest): GeneratedResponse<List<String>> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun urlMap(request: WireBodiesUrlMapRequest): GeneratedResponse<Map<String, String>> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun binary(request: WireBodiesBinaryRequest): GeneratedResponse<ByteArray> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun binaryList(request: WireBodiesBinaryListRequest): GeneratedResponse<List<ByteArray>> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun binaryMap(request: WireBodiesBinaryMapRequest): GeneratedResponse<Map<String, ByteArray>> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun instant(request: WireBodiesInstantRequest): GeneratedResponse<Instant> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun instantList(request: WireBodiesInstantListRequest): GeneratedResponse<List<Instant>> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun instantMap(request: WireBodiesInstantMapRequest): GeneratedResponse<Map<String, Instant>> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun day(request: WireBodiesDayRequest): GeneratedResponse<LocalDate> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun dayList(request: WireBodiesDayListRequest): GeneratedResponse<List<LocalDate>> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun dayMap(request: WireBodiesDayMapRequest): GeneratedResponse<Map<String, LocalDate>> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun time(request: WireBodiesTimeRequest): GeneratedResponse<LocalTime> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun timeList(request: WireBodiesTimeListRequest): GeneratedResponse<List<LocalTime>> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun timeMap(request: WireBodiesTimeMapRequest): GeneratedResponse<Map<String, LocalTime>> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun int(request: WireBodiesIntRequest): GeneratedResponse<Long> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun intList(request: WireBodiesIntListRequest): GeneratedResponse<List<Long>> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun intMap(request: WireBodiesIntMapRequest): GeneratedResponse<Map<String, Long>> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun double(request: WireBodiesDoubleRequest): GeneratedResponse<Double> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun doubleList(request: WireBodiesDoubleListRequest): GeneratedResponse<List<Double>> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun doubleMap(request: WireBodiesDoubleMapRequest): GeneratedResponse<Map<String, Double>> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun uint(request: WireBodiesUintRequest): GeneratedResponse<ULong> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun uintList(request: WireBodiesUintListRequest): GeneratedResponse<List<ULong>> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun uintMap(request: WireBodiesUintMapRequest): GeneratedResponse<Map<String, ULong>> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun uint64(request: WireBodiesUint64Request): GeneratedResponse<ULong> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun uint64List(request: WireBodiesUint64ListRequest): GeneratedResponse<List<ULong>> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun uint64Map(request: WireBodiesUint64MapRequest): GeneratedResponse<Map<String, ULong>> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun level(request: WireBodiesLevelRequest): GeneratedResponse<Level> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun levelList(request: WireBodiesLevelListRequest): GeneratedResponse<List<Level>> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun levelMap(request: WireBodiesLevelMapRequest): GeneratedResponse<Map<String, Level>> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun binaryNullableMap(request: WireBodiesBinaryNullableMapRequest): GeneratedResponse<Map<String, ByteArray?>> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun binaryLists(request: WireBodiesBinaryListsRequest): GeneratedResponse<Map<String, List<ByteArray>>> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun binaryLocalized(request: WireBodiesBinaryLocalizedRequest): GeneratedResponse<LocalizedData<ByteArray>> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun binaries(request: WireBodiesBinariesRequest): GeneratedResponse<Binaries> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun binaryPayload(request: WireBodiesBinaryPayloadRequest): GeneratedResponse<BinaryPayload> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun values(request: WireBodiesValuesRequest): GeneratedResponse<Values> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun shape(request: WireBodiesShapeRequest): GeneratedResponse<Shape> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun names(request: WireBodiesNamesRequest): GeneratedResponse<Names> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun presence(request: WireBodiesPresenceRequest): GeneratedResponse<Presence> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun namedShape(request: WireBodiesNamedShapeRequest): GeneratedResponse<NamedShape> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun members(request: WireBodiesMembersRequest): GeneratedResponse<Members> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun tag(request: WireBodiesTagRequest): GeneratedResponse<Tag> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun openFigure(request: WireBodiesOpenFigureRequest): GeneratedResponse<OpenFigure> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun closedFigure(request: WireBodiesClosedFigureRequest): GeneratedResponse<ClosedFigure> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)
}
