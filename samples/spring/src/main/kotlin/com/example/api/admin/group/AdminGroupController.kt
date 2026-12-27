// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.admin.group

import com.example.api.GeneratedJson
import com.example.api.GeneratedResponseEntityEncoder
import com.example.api.PagedResults
import com.example.api.PatchableValue
import com.example.api.admin.group.models.Group
import com.example.api.admin.group.models.IdGroup
import com.example.api.admin.group.models.IdentifiedGroup
import com.example.api.admin.group.models.PatchedGroup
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
class AdminGroupController(
    private val service: AdminGroupService,
) {
    private fun <T> badRequestOnParse(block: () -> T): T =
        try {
            block()
        } catch (exception: Exception) {
            throw ResponseStatusException(HttpStatus.BAD_REQUEST, exception.message, exception)
        }

    @PostMapping("/group", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun create(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            AdminGroupCreateRequest(
                body = GeneratedJson.decodeBody(serializer<Group>(), body, servletRequest),
            )
        val serviceResponse = service.create(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<IdGroup>(), validStatusCodes = setOf(200, 201))
    }

    @PutMapping("/group/{group_id}", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun update(
        servletRequest: HttpServletRequest,
        @PathVariable("group_id") groupId: String,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            AdminGroupUpdateRequest(
                groupId = this.badRequestOnParse { groupId.toLong() },
                body = GeneratedJson.decodeBody(serializer<Group>(), body, servletRequest),
            )
        val serviceResponse = service.update(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<IdGroup>(), validStatusCodes = setOf(200))
    }

    @PatchMapping("/group/{group_id}", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun patch(
        servletRequest: HttpServletRequest,
        @PathVariable("group_id") groupId: String,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            AdminGroupPatchRequest(
                groupId = this.badRequestOnParse { groupId.toLong() },
                body = GeneratedJson.decodeBody(serializer<PatchedGroup>(), body, servletRequest),
            )
        val serviceResponse = service.patch(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<IdGroup>(), validStatusCodes = setOf(200))
    }

    @DeleteMapping("/group/{group_id}")
    suspend fun delete(
        servletRequest: HttpServletRequest,
        @PathVariable("group_id") groupId: String,
    ): ResponseEntity<Unit> {

        val serviceRequest =
            AdminGroupDeleteRequest(
                groupId = this.badRequestOnParse { groupId.toLong() },
            )
        val serviceResponse = service.delete(serviceRequest)
        return GeneratedResponseEntityEncoder.empty(serviceResponse, validStatusCodes = setOf(200, 204, 205))
    }

    @GetMapping("/group", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun list(
        servletRequest: HttpServletRequest,
        @RequestParam("text", required = false) text: String? = null,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            AdminGroupListRequest(
                text = text,
            )
        val serviceResponse = service.list(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<PagedResults<IdentifiedGroup>>(), validStatusCodes = setOf(200))
    }

    @GetMapping("/group/{group_id}", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun `get`(
        servletRequest: HttpServletRequest,
        @PathVariable("group_id") groupId: String,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            AdminGroupGetRequest(
                groupId = this.badRequestOnParse { groupId.toLong() },
            )
        val serviceResponse = service.`get`(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<IdentifiedGroup>(), validStatusCodes = setOf(200))
    }
}
