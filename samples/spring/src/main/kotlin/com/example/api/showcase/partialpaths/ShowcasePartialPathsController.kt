// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.showcase.partialpaths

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
class ShowcasePartialPathsController(
    private val service: ShowcasePartialPathsService,
) {
    @GetMapping("/showcase/paths/items/{id}", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun item(
        servletRequest: HttpServletRequest,
        @PathVariable("id") id: String,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            ShowcasePartialPathsItemRequest(
                id = id,
            )
        val serviceResponse = this.service.item(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<RouteEcho>(), validStatusCodes = setOf(200))
    }

    @GetMapping("/showcase/paths/items/{id}:cancel", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun itemCancel(
        servletRequest: HttpServletRequest,
        @PathVariable("id") id: String,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            ShowcasePartialPathsItemCancelRequest(
                id = id,
            )
        val serviceResponse = this.service.itemCancel(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<RouteEcho>(), validStatusCodes = setOf(200))
    }

    @GetMapping("/showcase/paths/files/{name}.json", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun `file`(
        servletRequest: HttpServletRequest,
        @PathVariable("name") name: String,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            ShowcasePartialPathsFileRequest(
                name = name,
            )
        val serviceResponse = this.service.`file`(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<RouteEcho>(), validStatusCodes = setOf(200))
    }

    @GetMapping("/showcase/paths/prices/{literal0:\\x24\\x24}{amount}{literal1:\\x2a}", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun price(
        servletRequest: HttpServletRequest,
        @PathVariable("amount") amount: String,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            ShowcasePartialPathsPriceRequest(
                amount = amount,
            )
        val serviceResponse = this.service.price(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<RouteEcho>(), validStatusCodes = setOf(200))
    }

    @GetMapping("/showcase/paths/ranges/{low}..{high}", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun range(
        servletRequest: HttpServletRequest,
        @PathVariable("low") low: String,
        @PathVariable("high") high: String,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            ShowcasePartialPathsRangeRequest(
                low = low,
                high = high,
            )
        val serviceResponse = this.service.range(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<RouteEcho>(), validStatusCodes = setOf(200))
    }
}
