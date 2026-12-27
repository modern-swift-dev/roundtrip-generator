// Generated code. Do not edit.
package com.example.api.showcase.parameters

import com.example.api.GeneratedResponseEntityEncoder
import com.example.api.showcase.parameters.models.DateEcho
import jakarta.servlet.http.HttpServletRequest
import kotlinx.datetime.LocalDate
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
import kotlin.time.Instant

@RestController
class ShowcaseParametersController(
    private val service: ShowcaseParametersService,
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
                queryInstant = queryInstant?.let { this.badRequestOnParse { Instant.parse(it) } },
                headerDay = headerDay?.let { this.badRequestOnParse { LocalDate.parse(it) } },
                headerInstant = this.badRequestOnParse { Instant.parse(headerInstant) },
                cookieDay = this.badRequestOnParse { LocalDate.parse(cookieDay) },
                cookieInstant = cookieInstant?.let { this.badRequestOnParse { Instant.parse(it) } },
            )
        val serviceResponse = service.echoDates(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<DateEcho>(), validStatusCodes = setOf(200))
    }
}
