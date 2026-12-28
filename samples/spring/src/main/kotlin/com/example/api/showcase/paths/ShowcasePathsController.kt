// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.showcase.paths

import com.example.api.GeneratedResponseEntityEncoder
import com.example.api.showcase.routes.models.RouteEcho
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
class ShowcasePathsController(
    private val service: ShowcasePathsService,
) {
    @GetMapping("/showcase/paths/café au lait", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun plain(servletRequest: HttpServletRequest): ResponseEntity<ByteArray> {

        val serviceRequest = ShowcasePathsPlainRequest()
        val serviceResponse = this.service.plain(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<RouteEcho>(), validStatusCodes = setOf(200))
    }

    @GetMapping("/showcase/paths/café noir", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun encoded(servletRequest: HttpServletRequest): ResponseEntity<ByteArray> {

        val serviceRequest = ShowcasePathsEncodedRequest()
        val serviceResponse = this.service.encoded(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<RouteEcho>(), validStatusCodes = setOf(200))
    }

    @GetMapping("/showcase/paths/-._~!{literal0:\\x24}&'(){literal1:\\x2a}+,;=:@", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun punctuation(servletRequest: HttpServletRequest): ResponseEntity<ByteArray> {

        val serviceRequest = ShowcasePathsPunctuationRequest()
        val serviceResponse = this.service.punctuation(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<RouteEcho>(), validStatusCodes = setOf(200))
    }

    @GetMapping("/showcase/paths/fn(x)+;", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun punctuationEncoded(servletRequest: HttpServletRequest): ResponseEntity<ByteArray> {

        val serviceRequest = ShowcasePathsPunctuationEncodedRequest()
        val serviceResponse = this.service.punctuationEncoded(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<RouteEcho>(), validStatusCodes = setOf(200))
    }

    @GetMapping("/showcase/paths/{literal0:\\x2f\\x3f\\x23}%{literal1:\\x5c}", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun reserved(servletRequest: HttpServletRequest): ResponseEntity<ByteArray> {

        val serviceRequest = ShowcasePathsReservedRequest()
        val serviceResponse = this.service.reserved(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<RouteEcho>(), validStatusCodes = setOf(200))
    }

    @GetMapping("/showcase/paths/\"<>[{literal0:\\x5c}]^`|{literal1:\\x7b}x{literal2:\\x7d}", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun quoted(servletRequest: HttpServletRequest): ResponseEntity<ByteArray> {

        val serviceRequest = ShowcasePathsQuotedRequest()
        val serviceResponse = this.service.quoted(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<RouteEcho>(), validStatusCodes = setOf(200))
    }

    @GetMapping("/showcase/paths/100%", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun percent(servletRequest: HttpServletRequest): ResponseEntity<ByteArray> {

        val serviceRequest = ShowcasePathsPercentRequest()
        val serviceResponse = this.service.percent(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<RouteEcho>(), validStatusCodes = setOf(200))
    }

    @GetMapping("/showcase/paths/{literal0:\\x2a}/{literal1:\\x2a\\x2a}", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun wildcards(servletRequest: HttpServletRequest): ResponseEntity<ByteArray> {

        val serviceRequest = ShowcasePathsWildcardsRequest()
        val serviceResponse = this.service.wildcards(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<RouteEcho>(), validStatusCodes = setOf(200))
    }

    @GetMapping("/showcase/paths/items:batch", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun batch(servletRequest: HttpServletRequest): ResponseEntity<ByteArray> {

        val serviceRequest = ShowcasePathsBatchRequest()
        val serviceResponse = this.service.batch(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<RouteEcho>(), validStatusCodes = setOf(200))
    }

    @GetMapping("/showcase/paths/CASE", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun upper(servletRequest: HttpServletRequest): ResponseEntity<ByteArray> {

        val serviceRequest = ShowcasePathsUpperRequest()
        val serviceResponse = this.service.upper(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<RouteEcho>(), validStatusCodes = setOf(200))
    }

    @GetMapping("/showcase/paths/case", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun lower(servletRequest: HttpServletRequest): ResponseEntity<ByteArray> {

        val serviceRequest = ShowcasePathsLowerRequest()
        val serviceResponse = this.service.lower(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<RouteEcho>(), validStatusCodes = setOf(200))
    }

    @GetMapping("/showcase/paths/users/{user-id}", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun hyphen(
        servletRequest: HttpServletRequest,
        @PathVariable("user-id") userId: String,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            ShowcasePathsHyphenRequest(
                userId = userId,
            )
        val serviceResponse = this.service.hyphen(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<RouteEcho>(), validStatusCodes = setOf(200))
    }

    @GetMapping("/showcase/paths/groups/{parameter0}/a b", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun symbols(
        servletRequest: HttpServletRequest,
        @PathVariable("parameter0") groupId: String,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            ShowcasePathsSymbolsRequest(
                groupId = groupId,
            )
        val serviceResponse = this.service.symbols(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<RouteEcho>(), validStatusCodes = setOf(200))
    }
}
