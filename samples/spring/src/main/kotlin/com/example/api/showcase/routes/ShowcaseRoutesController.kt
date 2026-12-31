// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.showcase.routes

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
class ShowcaseRoutesController(
    private val service: ShowcaseRoutesService,
) {
    @GetMapping("/showcase/routes/users/{id}", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun getUser(
        servletRequest: HttpServletRequest,
        @PathVariable("id") id: String,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            ShowcaseRoutesGetUserRequest(
                id = id,
            )
        val serviceResponse = this.service.getUser(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<RouteEcho>(), validStatusCodes = setOf(200))
    }

    @DeleteMapping("/showcase/routes/users/{user_id}", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun deleteUser(
        servletRequest: HttpServletRequest,
        @PathVariable("user_id") userId: String,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            ShowcaseRoutesDeleteUserRequest(
                userId = userId,
            )
        val serviceResponse = this.service.deleteUser(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<RouteEcho>(), validStatusCodes = setOf(200))
    }

    @GetMapping("/showcase/routes/users/{user_id}/posts", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun listPosts(
        servletRequest: HttpServletRequest,
        @PathVariable("user_id") userId: String,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            ShowcaseRoutesListPostsRequest(
                userId = userId,
            )
        val serviceResponse = this.service.listPosts(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<RouteEcho>(), validStatusCodes = setOf(200))
    }

    @GetMapping("/showcase/routes/users/{owner}/posts/{id}", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun getPost(
        servletRequest: HttpServletRequest,
        @PathVariable("owner") owner: String,
        @PathVariable("id") id: String,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            ShowcaseRoutesGetPostRequest(
                owner = owner,
                id = id,
            )
        val serviceResponse = this.service.getPost(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<RouteEcho>(), validStatusCodes = setOf(200))
    }

    @GetMapping("/showcase/routes/users/me", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun getMe(servletRequest: HttpServletRequest): ResponseEntity<ByteArray> {

        val serviceRequest = ShowcaseRoutesGetMeRequest()
        val serviceResponse = this.service.getMe(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<RouteEcho>(), validStatusCodes = setOf(200))
    }

    @GetMapping("/showcase/routes/teams/my team/{section}", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun getMyTeamSection(
        servletRequest: HttpServletRequest,
        @PathVariable("section") section: String,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            ShowcaseRoutesGetMyTeamSectionRequest(
                section = section,
            )
        val serviceResponse = this.service.getMyTeamSection(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<RouteEcho>(), validStatusCodes = setOf(200))
    }

    @GetMapping("/showcase/routes/teams/{team}/{kind}/{entry}", produces = [MediaType.APPLICATION_JSON_VALUE])
    suspend fun getTeamEntry(
        servletRequest: HttpServletRequest,
        @PathVariable("team") team: String,
        @PathVariable("kind") kind: String,
        @PathVariable("entry") entry: String,
    ): ResponseEntity<ByteArray> {

        val serviceRequest =
            ShowcaseRoutesGetTeamEntryRequest(
                team = team,
                kind = kind,
                entry = entry,
            )
        val serviceResponse = this.service.getTeamEntry(serviceRequest)
        return GeneratedResponseEntityEncoder.json(serviceResponse, serializer<RouteEcho>(), validStatusCodes = setOf(200))
    }
}
