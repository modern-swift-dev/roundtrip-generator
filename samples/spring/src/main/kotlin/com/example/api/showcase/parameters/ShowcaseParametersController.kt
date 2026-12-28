// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.showcase.parameters

import com.example.api.GeneratedEventStreamEncoder
import com.example.api.GeneratedJson
import com.example.api.GeneratedMultipartPart
import com.example.api.GeneratedResponseEntityEncoder
import com.example.api.GeneratedSecuredOperation
import com.example.api.GeneratedSecurityMiddleware
import com.example.api.authorize
import com.example.api.parameterItems
import com.example.api.showcase.parameters.models.DateEcho
import com.example.api.showcase.parameters.models.TimeEcho
import com.example.api.showcase.parameters.models.ValueEcho
import com.example.api.showcase.shared.SampleVisibility
import jakarta.servlet.http.HttpServletRequest
import jakarta.servlet.http.Part
import kotlinx.datetime.LocalDate
import kotlinx.datetime.LocalTime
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
import org.springframework.web.servlet.mvc.method.annotation.SseEmitter
import kotlin.time.Instant

@RestController
class ShowcaseParametersController(
    private val service: ShowcaseParametersService,
    private val security: GeneratedSecurityMiddleware,
    private val eventStreams: GeneratedEventStreamEncoder,
) {
    private fun <T> badRequestOnParse(block: () -> T): T =
        try {
            block()
        } catch (exception: Exception) {
            throw ResponseStatusException(HttpStatus.BAD_REQUEST, exception.message, exception)
        }

    @GetMapping("/showcase/parameters/dates/{path_day}/{path_instant}", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun echoDates(
        servletRequest: HttpServletRequest,
        @PathVariable("path_day") pathDay: String,
        @PathVariable("path_instant") pathInstant: String,
        @RequestParam("query_day") queryDay: String,
        @RequestParam("query_instant", required = false) queryInstant: String? = null,
        @RequestHeader("X-Day", required = false) headerDay: String? = null,
        @RequestHeader("X-Instant") headerInstant: String,
        @CookieValue("cookie_day") cookieDay: String,
        @CookieValue("cookie_instant", required = false) cookieInstant: String? = null,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            ShowcaseParametersEchoDatesRequest(
                pathDay = this.badRequestOnParse { LocalDate.parse(pathDay) },
                pathInstant = this.badRequestOnParse { Instant.parse(pathInstant) },
                queryDay = this.badRequestOnParse { LocalDate.parse(queryDay) },
                queryInstant = queryInstant?.ifEmpty { null }?.let { this.badRequestOnParse { Instant.parse(it) } },
                headerDay = headerDay?.ifEmpty { null }?.let { this.badRequestOnParse { LocalDate.parse(it) } },
                headerInstant = this.badRequestOnParse { Instant.parse(headerInstant) },
                cookieDay = this.badRequestOnParse { LocalDate.parse(cookieDay) },
                cookieInstant = cookieInstant?.ifEmpty { null }?.let { this.badRequestOnParse { Instant.parse(it) } },
            )
        val serviceResponse = this.service.echoDates(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<DateEcho>(), validStatusCodes = setOf(200))
    }

    @GetMapping("/showcase/parameters/values/{path_numbers}", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun echoValues(
        servletRequest: HttpServletRequest,
        @PathVariable("path_numbers") pathNumbers: List<String>,
        @RequestParam("count") count: String,
        @RequestParam("signed", required = false) signed: String? = null,
        @RequestParam("unsigned", required = false) unsigned: String? = null,
        @RequestParam("wide", required = false) wide: String? = null,
        @RequestParam("whole", required = false) whole: String? = null,
        @RequestParam("flag", required = false) flag: String? = null,
        @RequestParam("visibility", required = false) visibility: String? = null,
        @RequestParam("text", required = false) text: String? = null,
        @RequestParam("filter[name]", required = false) filterName: String? = null,
        @RequestParam("numbers", required = false) numbers: List<String>? = null,
        @RequestParam("unsigned_numbers", required = false) unsignedNumbers: List<String>? = null,
        @RequestParam("texts", required = false) texts: List<String>? = null,
        @RequestParam("defaulted", required = false) defaulted: List<String>? = null,
        @RequestHeader("X-Number", required = false) headerNumber: String? = null,
        @RequestHeader("X-Text", required = false) headerText: String? = null,
        @RequestHeader("X-Numbers", required = false) headerNumbers: List<String>? = null,
        @RequestHeader("X-Texts", required = false) headerTexts: List<String>? = null,
        @CookieValue("cookie_number", required = false) cookieNumber: String? = null,
        @CookieValue("cookie_numbers", required = false) cookieNumbers: List<String>? = null,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            ShowcaseParametersEchoValuesRequest(
                pathNumbers = this.badRequestOnParse { pathNumbers.parameterItems().map { it.toLong() } },
                count = this.badRequestOnParse { count.toInt() },
                signed = signed?.ifEmpty { null }?.let { this.badRequestOnParse { it.toInt() } },
                unsigned = unsigned?.ifEmpty { null }?.let { this.badRequestOnParse { it.toUInt() } },
                wide = wide?.ifEmpty { null }?.let { this.badRequestOnParse { it.toULong() } },
                whole = whole?.ifEmpty { null }?.let { this.badRequestOnParse { it.toLong() } },
                flag = flag?.ifEmpty { null }?.let { this.badRequestOnParse { it.toBooleanStrict() } },
                visibility = visibility?.ifEmpty { null }?.let { this.badRequestOnParse { SampleVisibility.fromValue(it) } },
                text = text,
                filterName = filterName,
                numbers = numbers?.parameterItems()?.let { this.badRequestOnParse { it.map { it.toLong() } } },
                unsignedNumbers = unsignedNumbers?.parameterItems()?.let { this.badRequestOnParse { it.map { it.toUInt() } } },
                texts = texts?.parameterItems(),
                defaulted = defaulted?.parameterItems() ?: listOf("a", "b"),
                headerNumber = headerNumber?.ifEmpty { null }?.let { this.badRequestOnParse { it.toInt() } },
                headerText = headerText,
                headerNumbers = headerNumbers?.parameterItems()?.let { this.badRequestOnParse { it.map { it.toLong() } } },
                headerTexts = headerTexts?.parameterItems(),
                cookieNumber = cookieNumber?.ifEmpty { null }?.let { this.badRequestOnParse { it.toInt() } },
                cookieNumbers = cookieNumbers?.parameterItems()?.let { this.badRequestOnParse { it.map { it.toLong() } } },
            )
        val serviceResponse = this.service.echoValues(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<ValueEcho>(), validStatusCodes = setOf(200))
    }

    @PostMapping(
        "/showcase/parameters/times/{path_time}",
        consumes = [MediaType.APPLICATION_JSON_VALUE],
        produces = [MediaType.APPLICATION_JSON_VALUE],
    )
    suspend fun echoTimes(
        servletRequest: HttpServletRequest,
        @PathVariable("path_time") pathTime: String,
        @RequestParam("query_time") queryTime: String,
        @RequestHeader("X-Time") headerTime: String,
        @CookieValue("cookie_time", required = false) cookieTime: String? = null,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            ShowcaseParametersEchoTimesRequest(
                pathTime = this.badRequestOnParse { LocalTime.parse(pathTime) },
                queryTime = this.badRequestOnParse { LocalTime.parse(queryTime) },
                headerTime = this.badRequestOnParse { LocalTime.parse(headerTime) },
                cookieTime = cookieTime?.ifEmpty { null }?.let { this.badRequestOnParse { LocalTime.parse(it) } },
                body = GeneratedJson.decodeBody(serializer<TimeEcho>(), body, servletRequest),
            )
        val serviceResponse = this.service.echoTimes(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<TimeEcho>(), validStatusCodes = setOf(200))
    }

    @GeneratedSecuredOperation("Showcase.Parameters.EchoNames")
    @GetMapping("/showcase/parameters/names/{service}", produces = [MediaType.TEXT_EVENT_STREAM_VALUE])
    suspend fun echoNames(
        servletRequest: HttpServletRequest,
        @PathVariable("service") service: String,
        @RequestParam("values") values: List<String>,
        @RequestParam("security") security: String,
        @RequestParam("request", required = false) request: String? = null,
        @RequestHeader("X-Event-Streams") eventStreams: String,
        @RequestHeader("X-Client", required = false) client: String? = null,
        @CookieValue("cookies") cookies: String,
        @CookieValue("headers", required = false) headers: String? = null,
        @RequestHeader("Authorization", required = false) apiKey: String?,
    ): ResponseEntity<SseEmitter> {
        this.security.authorize(servletRequest, "Showcase.Parameters.EchoNames")
        val serviceRequest =
            ShowcaseParametersEchoNamesRequest(
                service = service,
                values = values.parameterItems(),
                security = security,
                request = request,
                eventStreams = eventStreams,
                client = client,
                cookies = cookies,
                headers = headers,
                apiKey = apiKey ?: throw ResponseStatusException(HttpStatus.BAD_REQUEST, "Missing Authorization header"),
            )
        val serviceResponse = this.service.echoNames(serviceRequest)
        return this.eventStreams.events(serviceResponse, validStatusCodes = setOf(200))
    }

    @GeneratedSecuredOperation("Showcase.Parameters.EchoParts")
    @PostMapping("/showcase/parameters/names", consumes = [MediaType.MULTIPART_FORM_DATA_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun echoParts(
        servletRequest: HttpServletRequest,
        @RequestHeader("Authorization", required = false) apiKey: String?,
        @RequestPart("service", required = false) service: Part?,
        @RequestPart("security", required = false) security: Part?,
        @RequestPart("eventStreams", required = false) eventStreams: Part?,
    ): ResponseEntity<ByteArray> {
        this.security.authorize(servletRequest, "Showcase.Parameters.EchoParts")
        val serviceRequest =
            ShowcaseParametersEchoPartsRequest(
                apiKey = apiKey ?: throw ResponseStatusException(HttpStatus.BAD_REQUEST, "Missing Authorization header"),
                body = mapOf("service" to service?.let(GeneratedMultipartPart::from), "security" to security?.let(GeneratedMultipartPart::from), "eventStreams" to eventStreams?.let(GeneratedMultipartPart::from)),
            )
        val serviceResponse = this.service.echoParts(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<List<String>>(), validStatusCodes = setOf(200))
    }
}
