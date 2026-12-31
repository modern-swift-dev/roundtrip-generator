// Generated code. Do not edit. Generator: KotlinApiGenerator.
package com.example.api.showcase.routes

import com.example.api.ApiOperationResult
import com.example.api.ApiResponse
import com.example.api.ApiResponseType
import com.example.api.RestClient
import com.example.api.showcase.routes.models.RouteEcho
import com.rickclephas.kmp.nativecoroutines.NativeCoroutines
import kotlinx.serialization.serializer

interface ShowcaseRoutesApi {
    @NativeCoroutines
    suspend fun getUser(request: GetUserOperation.Request): ApiOperationResult<RouteEcho>

    @NativeCoroutines
    suspend fun deleteUser(request: DeleteUserOperation.Request): ApiOperationResult<RouteEcho>

    @NativeCoroutines
    suspend fun listPosts(request: ListPostsOperation.Request): ApiOperationResult<RouteEcho>

    @NativeCoroutines
    suspend fun getPost(request: GetPostOperation.Request): ApiOperationResult<RouteEcho>

    @NativeCoroutines
    suspend fun getMe(request: GetMeOperation.Request): ApiOperationResult<RouteEcho>

    @NativeCoroutines
    suspend fun getMyTeamSection(request: GetMyTeamSectionOperation.Request): ApiOperationResult<RouteEcho>

    @NativeCoroutines
    suspend fun getTeamEntry(request: GetTeamEntryOperation.Request): ApiOperationResult<RouteEcho>
}


class ShowcaseRoutesApiService(
    private val client: RestClient,
) : ShowcaseRoutesApi {
    override suspend fun getUser(request: GetUserOperation.Request): ApiOperationResult<RouteEcho> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<RouteEcho>(typeName = "RouteEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun deleteUser(request: DeleteUserOperation.Request): ApiOperationResult<RouteEcho> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<RouteEcho>(typeName = "RouteEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun listPosts(request: ListPostsOperation.Request): ApiOperationResult<RouteEcho> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<RouteEcho>(typeName = "RouteEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun getPost(request: GetPostOperation.Request): ApiOperationResult<RouteEcho> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<RouteEcho>(typeName = "RouteEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun getMe(request: GetMeOperation.Request): ApiOperationResult<RouteEcho> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<RouteEcho>(typeName = "RouteEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun getMyTeamSection(request: GetMyTeamSectionOperation.Request): ApiOperationResult<RouteEcho> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<RouteEcho>(typeName = "RouteEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun getTeamEntry(request: GetTeamEntryOperation.Request): ApiOperationResult<RouteEcho> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<RouteEcho>(typeName = "RouteEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }
}
