// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.admin.consent

import com.example.api.GeneratedJson
import com.example.api.GeneratedResponseEntityEncoder
import com.example.api.admin.consent.models.Consent
import com.example.api.admin.consent.models.IdConsent
import com.example.api.admin.consent.models.IdentifiedConsent
import com.example.api.admin.consent.models.PatchedConsent
import jakarta.servlet.http.HttpServletRequest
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

@RestController
class AdminConsentController(
    private val service: AdminConsentService,
) {
    @PostMapping("/consent", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun create(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            AdminConsentCreateRequest(
                body = GeneratedJson.decodeBody(serializer<Consent>(), body, servletRequest),
            )
        val serviceResponse = this.service.create(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<IdConsent>(), validStatusCodes = setOf(200, 201))
    }

    @PatchMapping("/consent/{consent_id}", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun patch(
        servletRequest: HttpServletRequest,
        @PathVariable("consent_id") consentId: String,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            AdminConsentPatchRequest(
                consentId = consentId,
                body = GeneratedJson.decodeBody(serializer<PatchedConsent>(), body, servletRequest),
            )
        val serviceResponse = this.service.patch(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<IdConsent>(), validStatusCodes = setOf(200))
    }

    @GetMapping("/consent/{consent_id}", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun `get`(
        servletRequest: HttpServletRequest,
        @PathVariable("consent_id") consentId: String,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            AdminConsentGetRequest(
                consentId = consentId,
            )
        val serviceResponse = this.service.`get`(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<IdentifiedConsent>(), validStatusCodes = setOf(200))
    }
}
