// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.admin.role

import com.example.api.GeneratedJson
import com.example.api.GeneratedResponseEntityEncoder
import com.example.api.PagedResults
import com.example.api.PatchableValue
import com.example.api.admin.role.models.IdRole
import com.example.api.admin.role.models.IdentifiedRole
import com.example.api.admin.role.models.PatchedRole
import com.example.api.admin.role.models.Role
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
class AdminRoleController(
    private val service: AdminRoleService,
) {
    private fun <T> badRequestOnParse(block: () -> T): T =
        try {
            block()
        } catch (exception: Exception) {
            throw ResponseStatusException(HttpStatus.BAD_REQUEST, exception.message, exception)
        }

    @PostMapping("/role", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun create(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            AdminRoleCreateRequest(
                body = GeneratedJson.decodeBody(serializer<Role>(), body, servletRequest),
            )
        val serviceResponse = service.create(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<IdRole>(), validStatusCodes = setOf(200, 201))
    }

    @PutMapping("/role/{role_id}", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun update(
        servletRequest: HttpServletRequest,
        @PathVariable("role_id") roleId: String,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            AdminRoleUpdateRequest(
                roleId = this.badRequestOnParse { roleId.toLong() },
                body = GeneratedJson.decodeBody(serializer<Role>(), body, servletRequest),
            )
        val serviceResponse = service.update(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<IdRole>(), validStatusCodes = setOf(200))
    }

    @PatchMapping("/role/{role_id}", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun patch(
        servletRequest: HttpServletRequest,
        @PathVariable("role_id") roleId: String,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            AdminRolePatchRequest(
                roleId = this.badRequestOnParse { roleId.toLong() },
                body = GeneratedJson.decodeBody(serializer<PatchedRole>(), body, servletRequest),
            )
        val serviceResponse = service.patch(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<IdRole>(), validStatusCodes = setOf(200))
    }

    @DeleteMapping("/role/{role_id}")
    suspend fun delete(
        servletRequest: HttpServletRequest,
        @PathVariable("role_id") roleId: String,
    ): ResponseEntity<Unit> {

        val serviceRequest =
            AdminRoleDeleteRequest(
                roleId = this.badRequestOnParse { roleId.toLong() },
            )
        val serviceResponse = service.delete(serviceRequest)
        return GeneratedResponseEntityEncoder.empty(serviceResponse, validStatusCodes = setOf(200, 204, 205))
    }

    @GetMapping("/role", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun list(
        servletRequest: HttpServletRequest,
        @RequestParam("text", required = false) text: String? = null,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            AdminRoleListRequest(
                text = text,
            )
        val serviceResponse = service.list(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<PagedResults<IdentifiedRole>>(), validStatusCodes = setOf(200))
    }

    @GetMapping("/role/{role_id}", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun `get`(
        servletRequest: HttpServletRequest,
        @PathVariable("role_id") roleId: String,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            AdminRoleGetRequest(
                roleId = this.badRequestOnParse { roleId.toLong() },
            )
        val serviceResponse = service.`get`(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<IdentifiedRole>(), validStatusCodes = setOf(200))
    }
}
