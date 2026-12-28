// Generated code. Do not edit. Generator: KotlinApiGenerator.
package com.example.api.showcase.partialpaths

import com.example.api.ApiOperationResult
import com.example.api.ApiResponse
import com.example.api.ApiResponseType
import com.example.api.RestClient
import com.example.api.showcase.routes.models.RouteEcho
import com.rickclephas.kmp.nativecoroutines.NativeCoroutines
import kotlinx.serialization.serializer

interface ShowcasePartialPathsApi {
    @NativeCoroutines
    suspend fun item(request: ItemOperation.Request): ApiOperationResult<RouteEcho>

    @NativeCoroutines
    suspend fun itemCancel(request: ItemCancelOperation.Request): ApiOperationResult<RouteEcho>

    @NativeCoroutines
    suspend fun `file`(request: FileOperation.Request): ApiOperationResult<RouteEcho>

    @NativeCoroutines
    suspend fun price(request: PriceOperation.Request): ApiOperationResult<RouteEcho>

    @NativeCoroutines
    suspend fun range(request: RangeOperation.Request): ApiOperationResult<RouteEcho>
}


class ShowcasePartialPathsApiService(
    private val client: RestClient,
) : ShowcasePartialPathsApi {
    override suspend fun item(request: ItemOperation.Request): ApiOperationResult<RouteEcho> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<RouteEcho>(typeName = "RouteEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun itemCancel(request: ItemCancelOperation.Request): ApiOperationResult<RouteEcho> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<RouteEcho>(typeName = "RouteEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun `file`(request: FileOperation.Request): ApiOperationResult<RouteEcho> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<RouteEcho>(typeName = "RouteEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun price(request: PriceOperation.Request): ApiOperationResult<RouteEcho> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<RouteEcho>(typeName = "RouteEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun range(request: RangeOperation.Request): ApiOperationResult<RouteEcho> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<RouteEcho>(typeName = "RouteEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }
}
