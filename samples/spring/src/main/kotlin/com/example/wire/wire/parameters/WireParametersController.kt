// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.wire.wire.parameters

import com.example.wire.GeneratedHandshakeRequest
import com.example.wire.GeneratedMessageChannels
import com.example.wire.GeneratedResponseEntityEncoder
import com.example.wire.parameterItems
import com.example.wire.wire.parameters.models.Choice
import jakarta.servlet.http.HttpServletRequest
import kotlinx.coroutines.flow.Flow
import kotlinx.serialization.serializer
import org.springframework.http.HttpStatus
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
import org.springframework.web.server.ResponseStatusException
import org.springframework.web.socket.config.annotation.WebSocketConfigurer
import org.springframework.web.socket.config.annotation.WebSocketHandlerRegistry

@RestController
class WireParametersController(
    private val service: WireParametersService,
    private val messageChannels: GeneratedMessageChannels,
) : WebSocketConfigurer {
    override fun registerWebSocketHandlers(registry: WebSocketHandlerRegistry) {
        messageChannels.register(registry, "/wire/parameters/text/{text}/channel/{ids}", WireParametersChannelClientMessage, ::channel)
    }

    private fun <T> badRequestOnParse(block: () -> T): T =
        try {
            block()
        } catch (exception: Exception) {
            throw ResponseStatusException(HttpStatus.BAD_REQUEST, exception.message, exception)
        }

    @GetMapping("/wire/parameters/values_in_path/{values}", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun valuesInPath(
        servletRequest: HttpServletRequest,
        @PathVariable("values") values: String,
        @RequestParam("cookies") cookies: String,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireParametersValuesInPathRequest(
                values = values,
                cookies = cookies,
            )
        val serviceResponse = this.service.valuesInPath(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<String>(), validStatusCodes = setOf(200))
    }

    @GetMapping("/wire/parameters/values_in_query", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun valuesInQuery(
        servletRequest: HttpServletRequest,
        @RequestParam("values") values: String,
        @RequestParam("cookies", required = false) cookies: List<String>? = null,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireParametersValuesInQueryRequest(
                values = values,
                cookies = cookies?.parameterItems(),
            )
        val serviceResponse = this.service.valuesInQuery(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<String>(), validStatusCodes = setOf(200))
    }

    @GetMapping("/wire/parameters/values_in_optional_query", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun valuesInOptionalQuery(
        servletRequest: HttpServletRequest,
        @RequestParam("values", required = false) values: List<String>? = null,
        @RequestHeader("X-cookies") cookies: String,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireParametersValuesInOptionalQueryRequest(
                values = values?.parameterItems(),
                cookies = cookies,
            )
        val serviceResponse = this.service.valuesInOptionalQuery(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<String>(), validStatusCodes = setOf(200))
    }

    @GetMapping("/wire/parameters/values_in_header", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun valuesInHeader(
        servletRequest: HttpServletRequest,
        @RequestHeader("X-values") values: String,
        @RequestHeader("X-cookies", required = false) cookies: String? = null,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireParametersValuesInHeaderRequest(
                values = values,
                cookies = cookies,
            )
        val serviceResponse = this.service.valuesInHeader(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<String>(), validStatusCodes = setOf(200))
    }

    @GetMapping("/wire/parameters/values_in_optional_header", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun valuesInOptionalHeader(
        servletRequest: HttpServletRequest,
        @RequestHeader("X-values", required = false) values: String? = null,
        @CookieValue("cookies") cookies: String,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireParametersValuesInOptionalHeaderRequest(
                values = values,
                cookies = cookies,
            )
        val serviceResponse = this.service.valuesInOptionalHeader(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<String>(), validStatusCodes = setOf(200))
    }

    @GetMapping("/wire/parameters/values_in_cookie", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun valuesInCookie(
        servletRequest: HttpServletRequest,
        @CookieValue("values") values: String,
        @CookieValue("cookies", required = false) cookies: String? = null,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireParametersValuesInCookieRequest(
                values = values,
                cookies = cookies,
            )
        val serviceResponse = this.service.valuesInCookie(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<String>(), validStatusCodes = setOf(200))
    }

    @GetMapping("/wire/parameters/values_in_optional_cookie/{cookies}", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun valuesInOptionalCookie(
        servletRequest: HttpServletRequest,
        @CookieValue("values", required = false) values: String? = null,
        @PathVariable("cookies") cookies: String,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireParametersValuesInOptionalCookieRequest(
                values = values,
                cookies = cookies,
            )
        val serviceResponse = this.service.valuesInOptionalCookie(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<String>(), validStatusCodes = setOf(200))
    }

    @GetMapping("/wire/parameters/uint/{in_path}", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun uint(
        servletRequest: HttpServletRequest,
        @PathVariable("in_path") inPath: String,
        @RequestParam("in_query") inQuery: String,
        @RequestHeader("X-In-Header") xInHeader: String,
        @CookieValue("in_cookie") inCookie: String,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireParametersUintRequest(
                inPath = this.badRequestOnParse { inPath.toUInt() },
                inQuery = this.badRequestOnParse { inQuery.toUInt() },
                xInHeader = this.badRequestOnParse { xInHeader.toUInt() },
                inCookie = this.badRequestOnParse { inCookie.toUInt() },
            )
        val serviceResponse = this.service.uint(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<String>(), validStatusCodes = setOf(200))
    }

    @GetMapping("/wire/parameters/uint_list/{in_path}", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun uintList(
        servletRequest: HttpServletRequest,
        @PathVariable("in_path") inPath: List<String>,
        @RequestParam("in_query") inQuery: List<String>,
        @RequestHeader("X-In-Header") xInHeader: List<String>,
        @CookieValue("in_cookie") inCookie: List<String>,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireParametersUintListRequest(
                inPath = this.badRequestOnParse { inPath.parameterItems().map { it.toUInt() } },
                inQuery = this.badRequestOnParse { inQuery.parameterItems().map { it.toUInt() } },
                xInHeader = this.badRequestOnParse { xInHeader.parameterItems().map { it.toUInt() } },
                inCookie = this.badRequestOnParse { inCookie.parameterItems().map { it.toUInt() } },
            )
        val serviceResponse = this.service.uintList(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<String>(), validStatusCodes = setOf(200))
    }

    @GetMapping("/wire/parameters/uint16/{in_path}", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun uint16(
        servletRequest: HttpServletRequest,
        @PathVariable("in_path") inPath: String,
        @RequestParam("in_query") inQuery: String,
        @RequestHeader("X-In-Header") xInHeader: String,
        @CookieValue("in_cookie") inCookie: String,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireParametersUint16Request(
                inPath = this.badRequestOnParse { inPath.toUShort() },
                inQuery = this.badRequestOnParse { inQuery.toUShort() },
                xInHeader = this.badRequestOnParse { xInHeader.toUShort() },
                inCookie = this.badRequestOnParse { inCookie.toUShort() },
            )
        val serviceResponse = this.service.uint16(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<String>(), validStatusCodes = setOf(200))
    }

    @GetMapping("/wire/parameters/uint16_list/{in_path}", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun uint16List(
        servletRequest: HttpServletRequest,
        @PathVariable("in_path") inPath: List<String>,
        @RequestParam("in_query") inQuery: List<String>,
        @RequestHeader("X-In-Header") xInHeader: List<String>,
        @CookieValue("in_cookie") inCookie: List<String>,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireParametersUint16ListRequest(
                inPath = this.badRequestOnParse { inPath.parameterItems().map { it.toUShort() } },
                inQuery = this.badRequestOnParse { inQuery.parameterItems().map { it.toUShort() } },
                xInHeader = this.badRequestOnParse { xInHeader.parameterItems().map { it.toUShort() } },
                inCookie = this.badRequestOnParse { inCookie.parameterItems().map { it.toUShort() } },
            )
        val serviceResponse = this.service.uint16List(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<String>(), validStatusCodes = setOf(200))
    }

    @GetMapping("/wire/parameters/uint32/{in_path}", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun uint32(
        servletRequest: HttpServletRequest,
        @PathVariable("in_path") inPath: String,
        @RequestParam("in_query") inQuery: String,
        @RequestHeader("X-In-Header") xInHeader: String,
        @CookieValue("in_cookie") inCookie: String,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireParametersUint32Request(
                inPath = this.badRequestOnParse { inPath.toUInt() },
                inQuery = this.badRequestOnParse { inQuery.toUInt() },
                xInHeader = this.badRequestOnParse { xInHeader.toUInt() },
                inCookie = this.badRequestOnParse { inCookie.toUInt() },
            )
        val serviceResponse = this.service.uint32(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<String>(), validStatusCodes = setOf(200))
    }

    @GetMapping("/wire/parameters/uint32_list/{in_path}", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun uint32List(
        servletRequest: HttpServletRequest,
        @PathVariable("in_path") inPath: List<String>,
        @RequestParam("in_query") inQuery: List<String>,
        @RequestHeader("X-In-Header") xInHeader: List<String>,
        @CookieValue("in_cookie") inCookie: List<String>,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireParametersUint32ListRequest(
                inPath = this.badRequestOnParse { inPath.parameterItems().map { it.toUInt() } },
                inQuery = this.badRequestOnParse { inQuery.parameterItems().map { it.toUInt() } },
                xInHeader = this.badRequestOnParse { xInHeader.parameterItems().map { it.toUInt() } },
                inCookie = this.badRequestOnParse { inCookie.parameterItems().map { it.toUInt() } },
            )
        val serviceResponse = this.service.uint32List(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<String>(), validStatusCodes = setOf(200))
    }

    @GetMapping("/wire/parameters/uint64/{in_path}", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun uint64(
        servletRequest: HttpServletRequest,
        @PathVariable("in_path") inPath: String,
        @RequestParam("in_query") inQuery: String,
        @RequestHeader("X-In-Header") xInHeader: String,
        @CookieValue("in_cookie") inCookie: String,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireParametersUint64Request(
                inPath = this.badRequestOnParse { inPath.toULong() },
                inQuery = this.badRequestOnParse { inQuery.toULong() },
                xInHeader = this.badRequestOnParse { xInHeader.toULong() },
                inCookie = this.badRequestOnParse { inCookie.toULong() },
            )
        val serviceResponse = this.service.uint64(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<String>(), validStatusCodes = setOf(200))
    }

    @GetMapping("/wire/parameters/uint64_list/{in_path}", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun uint64List(
        servletRequest: HttpServletRequest,
        @PathVariable("in_path") inPath: List<String>,
        @RequestParam("in_query") inQuery: List<String>,
        @RequestHeader("X-In-Header") xInHeader: List<String>,
        @CookieValue("in_cookie") inCookie: List<String>,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireParametersUint64ListRequest(
                inPath = this.badRequestOnParse { inPath.parameterItems().map { it.toULong() } },
                inQuery = this.badRequestOnParse { inQuery.parameterItems().map { it.toULong() } },
                xInHeader = this.badRequestOnParse { xInHeader.parameterItems().map { it.toULong() } },
                inCookie = this.badRequestOnParse { inCookie.parameterItems().map { it.toULong() } },
            )
        val serviceResponse = this.service.uint64List(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<String>(), validStatusCodes = setOf(200))
    }

    @GetMapping("/wire/parameters/defaults", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun defaults(
        servletRequest: HttpServletRequest,
        @RequestParam("optional", required = false) optional: String? = null,
        @RequestParam("optional_list", required = false) optionalList: List<String>? = null,
        @RequestParam("defaulted", required = false) defaulted: String? = null,
        @RequestParam("defaulted_list", required = false) defaultedList: List<String>? = null,
        @RequestParam("defaulted_int", required = false) defaultedInt: String? = null,
        @RequestParam("defaulted_ints", required = false) defaultedInts: List<String>? = null,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireParametersDefaultsRequest(
                optional = optional?.ifEmpty { null }?.let { this.badRequestOnParse { it.toUInt() } },
                optionalList = optionalList?.parameterItems()?.let { this.badRequestOnParse { it.map { it.toULong() } } },
                defaulted = defaulted?.ifEmpty { null }?.let { this.badRequestOnParse { it.toUInt() } } ?: 4000000000u,
                defaultedList = defaultedList?.parameterItems()?.let { this.badRequestOnParse { it.map { it.toULong() } } } ?: listOf(1uL, 18446744073709551615uL),
                defaultedInt = defaultedInt?.ifEmpty { null }?.let { this.badRequestOnParse { it.toLong() } } ?: 5000000000L,
                defaultedInts = defaultedInts?.parameterItems()?.let { this.badRequestOnParse { it.map { it.toLong() } } } ?: listOf(Long.MIN_VALUE, 9223372036854775807L),
            )
        val serviceResponse = this.service.defaults(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<String>(), validStatusCodes = setOf(200))
    }

    @GetMapping("/wire/parameters/text/{text}", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun text(
        servletRequest: HttpServletRequest,
        @PathVariable("text") text: String,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireParametersTextRequest(
                text = text,
            )
        val serviceResponse = this.service.text(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<String>(), validStatusCodes = setOf(200))
    }

    @GetMapping("/wire/parameters/choice/{choice}", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun choice(
        servletRequest: HttpServletRequest,
        @PathVariable("choice") choice: String,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            WireParametersChoiceRequest(
                choice = this.badRequestOnParse { Choice.fromValue(choice) },
            )
        val serviceResponse = this.service.choice(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<String>(), validStatusCodes = setOf(200))
    }

    private suspend fun channel(
        servletRequest: GeneratedHandshakeRequest,
        incoming: Flow<WireParametersChannelClientMessage>,
    ): Flow<WireParametersChannelServerMessage> {

        val serviceRequest =
            WireParametersChannelRequest(
                text = servletRequest.pathVariable("text"),
                ids = GeneratedHandshakeRequest.parse("ids") { listOf(servletRequest.pathVariable("ids")).parameterItems().map { it.toUInt() } },
            )
        return this.service.channel(serviceRequest, incoming)
    }
}
