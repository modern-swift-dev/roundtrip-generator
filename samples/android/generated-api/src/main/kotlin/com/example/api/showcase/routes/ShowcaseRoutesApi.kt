// Generated code. Do not edit. Generator: KotlinAndroidApiGenerator.
package com.example.api.showcase.routes

import com.example.api.ApiOperationResult
import com.example.api.ApiRequest
import com.example.api.ApiRequestConvertible
import com.example.api.ApiRequestPath
import com.example.api.ApiResponse
import com.example.api.ApiResponseType
import com.example.api.RestClient
import com.example.api.showcase.routes.models.RouteEcho
import com.example.api.toApiPathSegment
import kotlinx.serialization.serializer

interface ShowcaseRoutesApi {
    suspend fun getUser(
        id: String,
    ): ApiOperationResult<RouteEcho>

    suspend fun deleteUser(
        userId: String,
    ): ApiOperationResult<RouteEcho>

    suspend fun listPosts(
        userId: String,
    ): ApiOperationResult<RouteEcho>

    suspend fun getPost(
        owner: String,
        id: String,
    ): ApiOperationResult<RouteEcho>

    suspend fun getMe(

    ): ApiOperationResult<RouteEcho>

    suspend fun getMyTeamSection(
        section: String,
    ): ApiOperationResult<RouteEcho>

    suspend fun getTeamEntry(
        team: String,
        kind: String,
        entry: String,
    ): ApiOperationResult<RouteEcho>
}


class ShowcaseRoutesApiService(
    private val client: RestClient,
) : ShowcaseRoutesApi {
    override suspend fun getUser(
        id: String,
    ): ApiOperationResult<RouteEcho> {
        val request = GetUserOperation.Request(id = id)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<RouteEcho>(typeName = "RouteEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun deleteUser(
        userId: String,
    ): ApiOperationResult<RouteEcho> {
        val request = DeleteUserOperation.Request(userId = userId)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<RouteEcho>(typeName = "RouteEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun listPosts(
        userId: String,
    ): ApiOperationResult<RouteEcho> {
        val request = ListPostsOperation.Request(userId = userId)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<RouteEcho>(typeName = "RouteEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun getPost(
        owner: String,
        id: String,
    ): ApiOperationResult<RouteEcho> {
        val request = GetPostOperation.Request(owner = owner, id = id)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<RouteEcho>(typeName = "RouteEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun getMe(

    ): ApiOperationResult<RouteEcho> {
        val request = GetMeOperation.Request()
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<RouteEcho>(typeName = "RouteEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun getMyTeamSection(
        section: String,
    ): ApiOperationResult<RouteEcho> {
        val request = GetMyTeamSectionOperation.Request(section = section)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<RouteEcho>(typeName = "RouteEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun getTeamEntry(
        team: String,
        kind: String,
        entry: String,
    ): ApiOperationResult<RouteEcho> {
        val request = GetTeamEntryOperation.Request(team = team, kind = kind, entry = entry)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<RouteEcho>(typeName = "RouteEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }
}
