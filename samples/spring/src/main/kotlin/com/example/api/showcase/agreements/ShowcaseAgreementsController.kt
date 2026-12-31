// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.showcase.agreements

import com.example.api.GeneratedJson
import com.example.api.GeneratedResponseEntityEncoder
import com.example.api.showcase.agreements.models.Agreement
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
class ShowcaseAgreementsController(
    private val service: ShowcaseAgreementsService,
) {
    @PostMapping("/showcase/agreements", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun createAgreement(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            ShowcaseAgreementsCreateAgreementRequest(
                body = GeneratedJson.decodeBody(serializer<Agreement>(), body, servletRequest),
            )
        val serviceResponse = this.service.createAgreement(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<Agreement>(), validStatusCodes = setOf(200))
    }

    @PutMapping("/showcase/agreements", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun replaceAgreements(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            ShowcaseAgreementsReplaceAgreementsRequest(
                body = GeneratedJson.decodeBody(serializer<List<Agreement>>(), body, servletRequest),
            )
        val serviceResponse = this.service.replaceAgreements(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<List<Agreement>>(), validStatusCodes = setOf(200))
    }
}
