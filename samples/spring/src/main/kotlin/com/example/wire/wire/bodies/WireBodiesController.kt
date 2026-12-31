// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.wire.wire.bodies

import com.example.wire.ByteArrayBase64Serializer
import com.example.wire.GeneratedJson
import com.example.wire.GeneratedResponseEntityEncoder
import com.example.wire.LocalTimeSerializer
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
import jakarta.servlet.http.HttpServletRequest
import kotlinx.datetime.LocalDate
import kotlinx.datetime.LocalTime
import kotlinx.serialization.builtins.ListSerializer
import kotlinx.serialization.builtins.MapSerializer
import kotlinx.serialization.builtins.nullable
import kotlinx.serialization.serializer
import org.springframework.http.MediaType
import org.springframework.http.ResponseEntity
import org.springframework.web.bind.annotation.CookieValue
import org.springframework.web.bind.annotation.DeleteMapping
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.PatchMapping
import org.springframework.web.bind.annotation.PathVariable
import org.springframework.web.bind.annotation.PostMapping
import org.springframework.web.bind.annotation.PutMapping
import org.springframework.web.bind.annotation.RequestBody
import org.springframework.web.bind.annotation.RequestHeader
import org.springframework.web.bind.annotation.RequestParam
import org.springframework.web.bind.annotation.RequestPart
import org.springframework.web.bind.annotation.RestController
import kotlin.time.Instant

@RestController
class WireBodiesController(
    private val service: WireBodiesService,
) {
    @PostMapping("/wire/bodies/string", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun string(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireBodiesStringRequest(
                body = GeneratedJson.decodeBody(serializer<String>(), body, servletRequest),
            )
        val serviceResponse = this.service.string(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<String>(), validStatusCodes = setOf(200))
    }

    @PostMapping("/wire/bodies/string/list", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun stringList(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireBodiesStringListRequest(
                body = GeneratedJson.decodeBody(serializer<List<String>>(), body, servletRequest),
            )
        val serviceResponse = this.service.stringList(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<List<String>>(), validStatusCodes = setOf(200))
    }

    @PostMapping("/wire/bodies/string/map", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun stringMap(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireBodiesStringMapRequest(
                body = GeneratedJson.decodeBody(serializer<Map<String, String>>(), body, servletRequest),
            )
        val serviceResponse = this.service.stringMap(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<Map<String, String>>(), validStatusCodes = setOf(200))
    }

    @PostMapping("/wire/bodies/uuid", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun uuid(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireBodiesUuidRequest(
                body = GeneratedJson.decodeBody(serializer<String>(), body, servletRequest),
            )
        val serviceResponse = this.service.uuid(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<String>(), validStatusCodes = setOf(200))
    }

    @PostMapping("/wire/bodies/uuid/list", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun uuidList(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireBodiesUuidListRequest(
                body = GeneratedJson.decodeBody(serializer<List<String>>(), body, servletRequest),
            )
        val serviceResponse = this.service.uuidList(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<List<String>>(), validStatusCodes = setOf(200))
    }

    @PostMapping("/wire/bodies/uuid/map", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun uuidMap(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireBodiesUuidMapRequest(
                body = GeneratedJson.decodeBody(serializer<Map<String, String>>(), body, servletRequest),
            )
        val serviceResponse = this.service.uuidMap(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<Map<String, String>>(), validStatusCodes = setOf(200))
    }

    @PostMapping("/wire/bodies/url", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun url(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireBodiesUrlRequest(
                body = GeneratedJson.decodeBody(serializer<String>(), body, servletRequest),
            )
        val serviceResponse = this.service.url(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<String>(), validStatusCodes = setOf(200))
    }

    @PostMapping("/wire/bodies/url/list", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun urlList(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireBodiesUrlListRequest(
                body = GeneratedJson.decodeBody(serializer<List<String>>(), body, servletRequest),
            )
        val serviceResponse = this.service.urlList(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<List<String>>(), validStatusCodes = setOf(200))
    }

    @PostMapping("/wire/bodies/url/map", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun urlMap(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireBodiesUrlMapRequest(
                body = GeneratedJson.decodeBody(serializer<Map<String, String>>(), body, servletRequest),
            )
        val serviceResponse = this.service.urlMap(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<Map<String, String>>(), validStatusCodes = setOf(200))
    }

    @PostMapping("/wire/bodies/binary", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun binary(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireBodiesBinaryRequest(
                body = GeneratedJson.decodeBody(ByteArrayBase64Serializer, body, servletRequest),
            )
        val serviceResponse = this.service.binary(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, ByteArrayBase64Serializer, validStatusCodes = setOf(200))
    }

    @PostMapping("/wire/bodies/binary/list", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun binaryList(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireBodiesBinaryListRequest(
                body = GeneratedJson.decodeBody(ListSerializer(ByteArrayBase64Serializer), body, servletRequest),
            )
        val serviceResponse = this.service.binaryList(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, ListSerializer(ByteArrayBase64Serializer), validStatusCodes = setOf(200))
    }

    @PostMapping("/wire/bodies/binary/map", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun binaryMap(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireBodiesBinaryMapRequest(
                body = GeneratedJson.decodeBody(MapSerializer(serializer<String>(), ByteArrayBase64Serializer), body, servletRequest),
            )
        val serviceResponse = this.service.binaryMap(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, MapSerializer(serializer<String>(), ByteArrayBase64Serializer), validStatusCodes = setOf(200))
    }

    @PostMapping("/wire/bodies/instant", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun instant(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireBodiesInstantRequest(
                body = GeneratedJson.decodeBody(serializer<Instant>(), body, servletRequest),
            )
        val serviceResponse = this.service.instant(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<Instant>(), validStatusCodes = setOf(200))
    }

    @PostMapping("/wire/bodies/instant/list", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun instantList(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireBodiesInstantListRequest(
                body = GeneratedJson.decodeBody(serializer<List<Instant>>(), body, servletRequest),
            )
        val serviceResponse = this.service.instantList(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<List<Instant>>(), validStatusCodes = setOf(200))
    }

    @PostMapping("/wire/bodies/instant/map", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun instantMap(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireBodiesInstantMapRequest(
                body = GeneratedJson.decodeBody(serializer<Map<String, Instant>>(), body, servletRequest),
            )
        val serviceResponse = this.service.instantMap(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<Map<String, Instant>>(), validStatusCodes = setOf(200))
    }

    @PostMapping("/wire/bodies/day", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun day(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireBodiesDayRequest(
                body = GeneratedJson.decodeBody(serializer<LocalDate>(), body, servletRequest),
            )
        val serviceResponse = this.service.day(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<LocalDate>(), validStatusCodes = setOf(200))
    }

    @PostMapping("/wire/bodies/day/list", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun dayList(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireBodiesDayListRequest(
                body = GeneratedJson.decodeBody(serializer<List<LocalDate>>(), body, servletRequest),
            )
        val serviceResponse = this.service.dayList(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<List<LocalDate>>(), validStatusCodes = setOf(200))
    }

    @PostMapping("/wire/bodies/day/map", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun dayMap(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireBodiesDayMapRequest(
                body = GeneratedJson.decodeBody(serializer<Map<String, LocalDate>>(), body, servletRequest),
            )
        val serviceResponse = this.service.dayMap(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<Map<String, LocalDate>>(), validStatusCodes = setOf(200))
    }

    @PostMapping("/wire/bodies/time", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun time(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireBodiesTimeRequest(
                body = GeneratedJson.decodeBody(LocalTimeSerializer, body, servletRequest),
            )
        val serviceResponse = this.service.time(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, LocalTimeSerializer, validStatusCodes = setOf(200))
    }

    @PostMapping("/wire/bodies/time/list", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun timeList(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireBodiesTimeListRequest(
                body = GeneratedJson.decodeBody(ListSerializer(LocalTimeSerializer), body, servletRequest),
            )
        val serviceResponse = this.service.timeList(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, ListSerializer(LocalTimeSerializer), validStatusCodes = setOf(200))
    }

    @PostMapping("/wire/bodies/time/map", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun timeMap(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireBodiesTimeMapRequest(
                body = GeneratedJson.decodeBody(MapSerializer(serializer<String>(), LocalTimeSerializer), body, servletRequest),
            )
        val serviceResponse = this.service.timeMap(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, MapSerializer(serializer<String>(), LocalTimeSerializer), validStatusCodes = setOf(200))
    }

    @PostMapping("/wire/bodies/int", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun int(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireBodiesIntRequest(
                body = GeneratedJson.decodeBody(serializer<Long>(), body, servletRequest),
            )
        val serviceResponse = this.service.int(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<Long>(), validStatusCodes = setOf(200))
    }

    @PostMapping("/wire/bodies/int/list", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun intList(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireBodiesIntListRequest(
                body = GeneratedJson.decodeBody(serializer<List<Long>>(), body, servletRequest),
            )
        val serviceResponse = this.service.intList(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<List<Long>>(), validStatusCodes = setOf(200))
    }

    @PostMapping("/wire/bodies/int/map", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun intMap(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireBodiesIntMapRequest(
                body = GeneratedJson.decodeBody(serializer<Map<String, Long>>(), body, servletRequest),
            )
        val serviceResponse = this.service.intMap(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<Map<String, Long>>(), validStatusCodes = setOf(200))
    }

    @PostMapping("/wire/bodies/double", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun double(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireBodiesDoubleRequest(
                body = GeneratedJson.decodeBody(serializer<Double>(), body, servletRequest),
            )
        val serviceResponse = this.service.double(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<Double>(), validStatusCodes = setOf(200))
    }

    @PostMapping("/wire/bodies/double/list", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun doubleList(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireBodiesDoubleListRequest(
                body = GeneratedJson.decodeBody(serializer<List<Double>>(), body, servletRequest),
            )
        val serviceResponse = this.service.doubleList(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<List<Double>>(), validStatusCodes = setOf(200))
    }

    @PostMapping("/wire/bodies/double/map", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun doubleMap(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireBodiesDoubleMapRequest(
                body = GeneratedJson.decodeBody(serializer<Map<String, Double>>(), body, servletRequest),
            )
        val serviceResponse = this.service.doubleMap(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<Map<String, Double>>(), validStatusCodes = setOf(200))
    }

    @PostMapping("/wire/bodies/uint", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun uint(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireBodiesUintRequest(
                body = GeneratedJson.decodeBody(serializer<ULong>(), body, servletRequest),
            )
        val serviceResponse = this.service.uint(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<ULong>(), validStatusCodes = setOf(200))
    }

    @PostMapping("/wire/bodies/uint/list", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun uintList(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireBodiesUintListRequest(
                body = GeneratedJson.decodeBody(serializer<List<ULong>>(), body, servletRequest),
            )
        val serviceResponse = this.service.uintList(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<List<ULong>>(), validStatusCodes = setOf(200))
    }

    @PostMapping("/wire/bodies/uint/map", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun uintMap(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireBodiesUintMapRequest(
                body = GeneratedJson.decodeBody(serializer<Map<String, ULong>>(), body, servletRequest),
            )
        val serviceResponse = this.service.uintMap(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<Map<String, ULong>>(), validStatusCodes = setOf(200))
    }

    @PostMapping("/wire/bodies/uint64", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun uint64(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireBodiesUint64Request(
                body = GeneratedJson.decodeBody(serializer<ULong>(), body, servletRequest),
            )
        val serviceResponse = this.service.uint64(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<ULong>(), validStatusCodes = setOf(200))
    }

    @PostMapping("/wire/bodies/uint64/list", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun uint64List(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireBodiesUint64ListRequest(
                body = GeneratedJson.decodeBody(serializer<List<ULong>>(), body, servletRequest),
            )
        val serviceResponse = this.service.uint64List(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<List<ULong>>(), validStatusCodes = setOf(200))
    }

    @PostMapping("/wire/bodies/uint64/map", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun uint64Map(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireBodiesUint64MapRequest(
                body = GeneratedJson.decodeBody(serializer<Map<String, ULong>>(), body, servletRequest),
            )
        val serviceResponse = this.service.uint64Map(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<Map<String, ULong>>(), validStatusCodes = setOf(200))
    }

    @PostMapping("/wire/bodies/level", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun level(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireBodiesLevelRequest(
                body = GeneratedJson.decodeBody(serializer<Level>(), body, servletRequest),
            )
        val serviceResponse = this.service.level(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<Level>(), validStatusCodes = setOf(200))
    }

    @PostMapping("/wire/bodies/level/list", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun levelList(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireBodiesLevelListRequest(
                body = GeneratedJson.decodeBody(serializer<List<Level>>(), body, servletRequest),
            )
        val serviceResponse = this.service.levelList(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<List<Level>>(), validStatusCodes = setOf(200))
    }

    @PostMapping("/wire/bodies/level/map", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun levelMap(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireBodiesLevelMapRequest(
                body = GeneratedJson.decodeBody(serializer<Map<String, Level>>(), body, servletRequest),
            )
        val serviceResponse = this.service.levelMap(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<Map<String, Level>>(), validStatusCodes = setOf(200))
    }

    @PostMapping(
        "/wire/bodies/binary/nullable-map",
        consumes = [MediaType.APPLICATION_JSON_VALUE],
        produces = [MediaType.APPLICATION_JSON_VALUE],
    )
    suspend fun binaryNullableMap(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireBodiesBinaryNullableMapRequest(
                body = GeneratedJson.decodeBody(MapSerializer(serializer<String>(), ByteArrayBase64Serializer.nullable), body, servletRequest),
            )
        val serviceResponse = this.service.binaryNullableMap(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, MapSerializer(serializer<String>(), ByteArrayBase64Serializer.nullable), validStatusCodes = setOf(200))
    }

    @PostMapping("/wire/bodies/binary/lists", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun binaryLists(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireBodiesBinaryListsRequest(
                body = GeneratedJson.decodeBody(MapSerializer(serializer<String>(), ListSerializer(ByteArrayBase64Serializer)), body, servletRequest),
            )
        val serviceResponse = this.service.binaryLists(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, MapSerializer(serializer<String>(), ListSerializer(ByteArrayBase64Serializer)), validStatusCodes = setOf(200))
    }

    @PostMapping("/wire/bodies/binary/localized", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun binaryLocalized(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireBodiesBinaryLocalizedRequest(
                body = GeneratedJson.decodeBody(LocalizedData.serializer(ByteArrayBase64Serializer), body, servletRequest),
            )
        val serviceResponse = this.service.binaryLocalized(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, LocalizedData.serializer(ByteArrayBase64Serializer), validStatusCodes = setOf(200))
    }

    @PostMapping("/wire/bodies/binaries", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun binaries(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireBodiesBinariesRequest(
                body = GeneratedJson.decodeBody(serializer<Binaries>(), body, servletRequest),
            )
        val serviceResponse = this.service.binaries(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<Binaries>(), validStatusCodes = setOf(200))
    }

    @PostMapping("/wire/bodies/binary-payload", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun binaryPayload(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireBodiesBinaryPayloadRequest(
                body = GeneratedJson.decodeBody(serializer<BinaryPayload>(), body, servletRequest),
            )
        val serviceResponse = this.service.binaryPayload(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<BinaryPayload>(), validStatusCodes = setOf(200))
    }

    @PostMapping("/wire/bodies/values", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun values(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireBodiesValuesRequest(
                body = GeneratedJson.decodeBody(serializer<Values>(), body, servletRequest),
            )
        val serviceResponse = this.service.values(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<Values>(), validStatusCodes = setOf(200))
    }

    @PostMapping("/wire/bodies/shape", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun shape(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireBodiesShapeRequest(
                body = GeneratedJson.decodeBody(serializer<Shape>(), body, servletRequest),
            )
        val serviceResponse = this.service.shape(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<Shape>(), validStatusCodes = setOf(200))
    }

    @PostMapping("/wire/bodies/names", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun names(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireBodiesNamesRequest(
                body = GeneratedJson.decodeBody(serializer<Names>(), body, servletRequest),
            )
        val serviceResponse = this.service.names(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<Names>(), validStatusCodes = setOf(200))
    }

    @PostMapping("/wire/bodies/presence", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun presence(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireBodiesPresenceRequest(
                body = GeneratedJson.decodeBody(serializer<Presence>(), body, servletRequest),
            )
        val serviceResponse = this.service.presence(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<Presence>(), validStatusCodes = setOf(200))
    }

    @PostMapping("/wire/bodies/named-shape", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun namedShape(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireBodiesNamedShapeRequest(
                body = GeneratedJson.decodeBody(serializer<NamedShape>(), body, servletRequest),
            )
        val serviceResponse = this.service.namedShape(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<NamedShape>(), validStatusCodes = setOf(200))
    }

    @PostMapping("/wire/bodies/members", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun members(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireBodiesMembersRequest(
                body = GeneratedJson.decodeBody(serializer<Members>(), body, servletRequest),
            )
        val serviceResponse = this.service.members(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<Members>(), validStatusCodes = setOf(200))
    }

    @PostMapping("/wire/bodies/tag", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun tag(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireBodiesTagRequest(
                body = GeneratedJson.decodeBody(serializer<Tag>(), body, servletRequest),
            )
        val serviceResponse = this.service.tag(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<Tag>(), validStatusCodes = setOf(200))
    }

    @PostMapping("/wire/bodies/open-figure", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun openFigure(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireBodiesOpenFigureRequest(
                body = GeneratedJson.decodeBody(serializer<OpenFigure>(), body, servletRequest),
            )
        val serviceResponse = this.service.openFigure(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<OpenFigure>(), validStatusCodes = setOf(200))
    }

    @PostMapping("/wire/bodies/closed-figure", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun closedFigure(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireBodiesClosedFigureRequest(
                body = GeneratedJson.decodeBody(serializer<ClosedFigure>(), body, servletRequest),
            )
        val serviceResponse = this.service.closedFigure(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<ClosedFigure>(), validStatusCodes = setOf(200))
    }
}
