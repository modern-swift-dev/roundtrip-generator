// Generated code. Do not edit. Generator: KotlinAndroidApiGenerator.
package com.example.api.showcase.partialpaths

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

interface ShowcasePartialPathsApi {
    suspend fun item(
        id: String,
    ): ApiOperationResult<RouteEcho>

    suspend fun itemCancel(
        id: String,
    ): ApiOperationResult<RouteEcho>

    suspend fun `file`(
        name: String,
    ): ApiOperationResult<RouteEcho>

    suspend fun price(
        amount: String,
    ): ApiOperationResult<RouteEcho>

    suspend fun range(
        low: String,
        high: String,
    ): ApiOperationResult<RouteEcho>
}


class ShowcasePartialPathsApiService(
    private val client: RestClient,
) : ShowcasePartialPathsApi {
    override suspend fun item(
        id: String,
    ): ApiOperationResult<RouteEcho> {
        val request = ItemOperation.Request(id = id)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<RouteEcho>(typeName = "RouteEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun itemCancel(
        id: String,
    ): ApiOperationResult<RouteEcho> {
        val request = ItemCancelOperation.Request(id = id)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<RouteEcho>(typeName = "RouteEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun `file`(
        name: String,
    ): ApiOperationResult<RouteEcho> {
        val request = FileOperation.Request(name = name)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<RouteEcho>(typeName = "RouteEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun price(
        amount: String,
    ): ApiOperationResult<RouteEcho> {
        val request = PriceOperation.Request(amount = amount)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<RouteEcho>(typeName = "RouteEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun range(
        low: String,
        high: String,
    ): ApiOperationResult<RouteEcho> {
        val request = RangeOperation.Request(low = low, high = high)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<RouteEcho>(typeName = "RouteEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }
}
