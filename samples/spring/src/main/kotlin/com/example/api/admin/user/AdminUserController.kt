// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.admin.user

import com.example.api.GeneratedJson
import com.example.api.GeneratedResponseEntityEncoder
import com.example.api.PagedResults
import com.example.api.PatchableValue
import com.example.api.admin.user.models.IdUser
import com.example.api.admin.user.models.IdentifiedUser
import com.example.api.admin.user.models.PatchedUser
import com.example.api.admin.user.models.User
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
class AdminUserController(
    private val service: AdminUserService,
) {
    private fun <T> badRequestOnParse(block: () -> T): T =
        try {
            block()
        } catch (exception: Exception) {
            throw ResponseStatusException(HttpStatus.BAD_REQUEST, exception.message, exception)
        }

    @PostMapping("/user", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun create(
        servletRequest: HttpServletRequest,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            AdminUserCreateRequest(
                body = GeneratedJson.decodeBody(serializer<User>(), body, servletRequest),
            )
        val serviceResponse = service.create(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<IdUser>(), validStatusCodes = setOf(200, 201))
    }

    @PutMapping("/user/{user_id}", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun update(
        servletRequest: HttpServletRequest,
        @PathVariable("user_id") userId: String,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            AdminUserUpdateRequest(
                userId = this.badRequestOnParse { userId.toLong() },
                body = GeneratedJson.decodeBody(serializer<User>(), body, servletRequest),
            )
        val serviceResponse = service.update(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<IdUser>(), validStatusCodes = setOf(200))
    }

    @PatchMapping("/user/{user_id}", consumes = [MediaType.APPLICATION_JSON_VALUE], produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun patch(
        servletRequest: HttpServletRequest,
        @PathVariable("user_id") userId: String,
        @RequestBody body: ByteArray,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            AdminUserPatchRequest(
                userId = this.badRequestOnParse { userId.toLong() },
                body = GeneratedJson.decodeBody(serializer<PatchedUser>(), body, servletRequest),
            )
        val serviceResponse = service.patch(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<IdUser>(), validStatusCodes = setOf(200))
    }

    @DeleteMapping("/user/{user_id}")
    suspend fun delete(
        servletRequest: HttpServletRequest,
        @PathVariable("user_id") userId: String,
    ): ResponseEntity<Unit> {

        val serviceRequest =
            AdminUserDeleteRequest(
                userId = this.badRequestOnParse { userId.toLong() },
            )
        val serviceResponse = service.delete(serviceRequest)
        return GeneratedResponseEntityEncoder.empty(serviceResponse, validStatusCodes = setOf(200, 204, 205))
    }

    @GetMapping("/user", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun list(
        servletRequest: HttpServletRequest,
        @RequestParam("text", required = false) text: String? = null,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            AdminUserListRequest(
                text = text,
            )
        val serviceResponse = service.list(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<PagedResults<IdentifiedUser>>(), validStatusCodes = setOf(200))
    }

    @GetMapping("/user/{user_id}", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun `get`(
        servletRequest: HttpServletRequest,
        @PathVariable("user_id") userId: String,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            AdminUserGetRequest(
                userId = this.badRequestOnParse { userId.toLong() },
            )
        val serviceResponse = service.`get`(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<IdentifiedUser>(), validStatusCodes = setOf(200))
    }
}
