// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.showcase.eventstreams

import com.example.api.GeneratedEventStreamEncoder
import com.example.api.GeneratedJson
import com.example.api.GeneratedResponseEntityEncoder
import com.example.api.GeneratedSecuredOperation
import com.example.api.GeneratedSecurityMiddleware
import com.example.api.authorize
import com.example.api.showcase.eventstreams.models.ReportRequest
import jakarta.servlet.http.HttpServletRequest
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

@RestController
class ShowcaseEventStreamsController(
    private val service: ShowcaseEventStreamsService,
    private val security: GeneratedSecurityMiddleware,
    private val eventStreams: GeneratedEventStreamEncoder,
) {
    @GetMapping("/showcase/events/notifications", produces = [MediaType.TEXT_EVENT_STREAM_VALUE])
    suspend fun watchNotifications(
        servletRequest: HttpServletRequest,
        @RequestParam("channel", required = false) channel: String? = null,
        @RequestHeader("Last-Event-ID", required = false) lastEventId: String? = null,
    ): ResponseEntity<SseEmitter> {

        val serviceRequest =
            ShowcaseEventStreamsWatchNotificationsRequest(
                channel = channel,
                lastEventId = lastEventId,
            )
        val serviceResponse = this.service.watchNotifications(serviceRequest)
        return this.eventStreams.messages(serviceResponse, validStatusCodes = setOf(200))
    }

    @GeneratedSecuredOperation("Showcase.EventStreams.GenerateReport")
    @PostMapping("/showcase/events/reports", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.TEXT_EVENT_STREAM_VALUE])
    suspend fun generateReport(
        servletRequest: HttpServletRequest,
        @RequestHeader("Authorization", required = false) apiKey: String?,
        @RequestBody body: ByteArray,
    ): ResponseEntity<SseEmitter> {
        this.security.authorize(servletRequest, "Showcase.EventStreams.GenerateReport")
        val serviceRequest =
            ShowcaseEventStreamsGenerateReportRequest(
                apiKey = apiKey ?: throw ResponseStatusException(HttpStatus.BAD_REQUEST, "Missing Authorization header"),
                body = GeneratedJson.decodeBody(serializer<ReportRequest>(), body, servletRequest),
            )
        val serviceResponse = this.service.generateReport(serviceRequest)
        return this.eventStreams.events(serviceResponse, validStatusCodes = setOf(200))
    }
}
