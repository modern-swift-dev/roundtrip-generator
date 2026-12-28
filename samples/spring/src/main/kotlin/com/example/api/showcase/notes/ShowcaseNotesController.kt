// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.showcase.notes

import com.example.api.GeneratedJson
import com.example.api.GeneratedResponseEntityEncoder
import com.example.api.showcase.notes.models.NotePair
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
class ShowcaseNotesController(
    private val service: ShowcaseNotesService,
) {
    @PostMapping("/showcase/notes", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun echoNotes(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            ShowcaseNotesEchoNotesRequest(
                body = GeneratedJson.decodeBody(serializer<NotePair>(), body, servletRequest),
            )
        val serviceResponse = this.service.echoNotes(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<NotePair>(), validStatusCodes = setOf(200))
    }
}
