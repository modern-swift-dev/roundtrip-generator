// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.showcase.routes

import com.example.api.GeneratedResponse
import com.example.api.showcase.routes.models.RouteEcho
import org.springframework.context.annotation.Fallback
import org.springframework.http.HttpStatus
import org.springframework.stereotype.Service
import org.springframework.web.server.ResponseStatusException

interface ShowcaseRoutesService {
    suspend fun getUser(request: ShowcaseRoutesGetUserRequest): GeneratedResponse<RouteEcho>

    suspend fun deleteUser(request: ShowcaseRoutesDeleteUserRequest): GeneratedResponse<RouteEcho>

    suspend fun listPosts(request: ShowcaseRoutesListPostsRequest): GeneratedResponse<RouteEcho>

    suspend fun getPost(request: ShowcaseRoutesGetPostRequest): GeneratedResponse<RouteEcho>

    suspend fun getMe(request: ShowcaseRoutesGetMeRequest): GeneratedResponse<RouteEcho>

    suspend fun getMyTeamSection(request: ShowcaseRoutesGetMyTeamSectionRequest): GeneratedResponse<RouteEcho>

    suspend fun getTeamEntry(request: ShowcaseRoutesGetTeamEntryRequest): GeneratedResponse<RouteEcho>
}

@Fallback
@Service
class NotImplementedShowcaseRoutesService : ShowcaseRoutesService {
    override suspend fun getUser(request: ShowcaseRoutesGetUserRequest): GeneratedResponse<RouteEcho> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun deleteUser(request: ShowcaseRoutesDeleteUserRequest): GeneratedResponse<RouteEcho> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun listPosts(request: ShowcaseRoutesListPostsRequest): GeneratedResponse<RouteEcho> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun getPost(request: ShowcaseRoutesGetPostRequest): GeneratedResponse<RouteEcho> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun getMe(request: ShowcaseRoutesGetMeRequest): GeneratedResponse<RouteEcho> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun getMyTeamSection(request: ShowcaseRoutesGetMyTeamSectionRequest): GeneratedResponse<RouteEcho> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun getTeamEntry(request: ShowcaseRoutesGetTeamEntryRequest): GeneratedResponse<RouteEcho> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)
}
