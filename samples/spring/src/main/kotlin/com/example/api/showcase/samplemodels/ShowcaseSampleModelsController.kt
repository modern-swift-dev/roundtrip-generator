// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.showcase.samplemodels

import com.example.api.AuditStamp
import com.example.api.DateInterval
import com.example.api.GeneratedJson
import com.example.api.GeneratedResponseEntityEncoder
import com.example.api.GeneratedSecuredOperation
import com.example.api.GeneratedSecurityMiddleware
import com.example.api.NamedObject
import com.example.api.authorize
import com.example.api.parameterItems
import com.example.api.showcase.samplemodels.models.PrimitiveMatrix
import com.example.api.showcase.samplemodels.models.SampleScore
import com.example.api.showcase.shared.EmailNotification
import com.example.api.showcase.shared.NotificationEnvelope
import com.example.api.showcase.shared.PushNotification
import com.example.api.showcase.shared.SampleVisibility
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

@RestController
class ShowcaseSampleModelsController(
    private val service: ShowcaseSampleModelsService,
    private val security: GeneratedSecurityMiddleware,
) {
    private fun <T> badRequestOnParse(block: () -> T): T =
        try {
            block()
        } catch (exception: Exception) {
            throw ResponseStatusException(HttpStatus.BAD_REQUEST, exception.message, exception)
        }

    @GeneratedSecuredOperation("Showcase.SampleModels.GetMatrix", optional = true)
    @GetMapping("/showcase/matrix/{matrix_id}", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun getMatrix(
        servletRequest: HttpServletRequest,
        @PathVariable("matrix_id") matrixId: String,
        @RequestParam("visible", required = false) visible: String? = null,
        @RequestParam("visibility", required = false) visibility: String? = null,
        @RequestParam("scores", required = false) scores: List<String>? = null,
        @RequestHeader("X-Trace-Id", required = false) traceId: String? = null,
        @CookieValue("sample_session", required = false) sampleSession: String? = null,
        @RequestHeader("Authorization", required = false) apiKey: String? = null,
    ): ResponseEntity<ByteArray> {
        security.authorize(servletRequest, "Showcase.SampleModels.GetMatrix", optional = true)
        val serviceRequest =
            ShowcaseSampleModelsGetMatrixRequest(
                matrixId = matrixId,
                visible = visible?.ifEmpty { null }?.let { this.badRequestOnParse { it.toBooleanStrict() } } ?: true,
                visibility = visibility?.ifEmpty { null }?.let { this.badRequestOnParse { SampleVisibility.fromValue(it) } } ?: SampleVisibility.fromValue("public"),
                scores = scores?.parameterItems()?.let { this.badRequestOnParse { it.map { SampleScore.fromValue(it.toLong()) } } } ?: listOf(SampleScore.fromValue(100L)),
                traceId = traceId,
                sampleSession = sampleSession,
                apiKey = apiKey,
            )
        val serviceResponse = service.getMatrix(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<PrimitiveMatrix>(), validStatusCodes = setOf(200))
    }

    @GeneratedSecuredOperation("Showcase.SampleModels.CreateNotification")
    @PostMapping("/showcase/notifications", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun createNotification(
        servletRequest: HttpServletRequest,
        @RequestHeader("Idempotency-Key", required = false) idempotencyKey: String? = null,
        @RequestHeader("Authorization", required = false) apiKey: String?,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {
        security.authorize(servletRequest, "Showcase.SampleModels.CreateNotification")
        val serviceRequest =
            ShowcaseSampleModelsCreateNotificationRequest(
                idempotencyKey = idempotencyKey,
                apiKey = apiKey ?: throw ResponseStatusException(HttpStatus.BAD_REQUEST, "Missing Authorization header"),
                body = GeneratedJson.decodeBody(serializer<NotificationEnvelope>(), body, servletRequest),
            )
        val serviceResponse = service.createNotification(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<NotificationEnvelope>(), validStatusCodes = setOf(200, 201, 202))
    }

    // Skipped followRuntimeUrl: runtime paths cannot be registered by a backend.
}
