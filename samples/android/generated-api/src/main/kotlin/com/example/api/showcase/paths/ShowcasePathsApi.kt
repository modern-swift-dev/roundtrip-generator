// Generated code. Do not edit. Generator: KotlinAndroidApiGenerator.
package com.example.api.showcase.paths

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

interface ShowcasePathsApi {
    suspend fun plain(

    ): ApiOperationResult<RouteEcho>

    suspend fun encoded(

    ): ApiOperationResult<RouteEcho>

    suspend fun punctuation(

    ): ApiOperationResult<RouteEcho>

    suspend fun punctuationEncoded(

    ): ApiOperationResult<RouteEcho>

    suspend fun reserved(

    ): ApiOperationResult<RouteEcho>

    suspend fun quoted(

    ): ApiOperationResult<RouteEcho>

    suspend fun percent(

    ): ApiOperationResult<RouteEcho>

    suspend fun wildcards(

    ): ApiOperationResult<RouteEcho>

    suspend fun batch(

    ): ApiOperationResult<RouteEcho>

    suspend fun upper(

    ): ApiOperationResult<RouteEcho>

    suspend fun lower(

    ): ApiOperationResult<RouteEcho>

    suspend fun hyphen(
        userId: String,
    ): ApiOperationResult<RouteEcho>

    suspend fun symbols(
        groupId: String,
    ): ApiOperationResult<RouteEcho>
}


class ShowcasePathsApiService(
    private val client: RestClient,
) : ShowcasePathsApi {
    override suspend fun plain(

    ): ApiOperationResult<RouteEcho> {
        val request = PlainOperation.Request()
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<RouteEcho>(typeName = "RouteEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun encoded(

    ): ApiOperationResult<RouteEcho> {
        val request = EncodedOperation.Request()
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<RouteEcho>(typeName = "RouteEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun punctuation(

    ): ApiOperationResult<RouteEcho> {
        val request = PunctuationOperation.Request()
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<RouteEcho>(typeName = "RouteEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun punctuationEncoded(

    ): ApiOperationResult<RouteEcho> {
        val request = PunctuationEncodedOperation.Request()
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<RouteEcho>(typeName = "RouteEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun reserved(

    ): ApiOperationResult<RouteEcho> {
        val request = ReservedOperation.Request()
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<RouteEcho>(typeName = "RouteEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun quoted(

    ): ApiOperationResult<RouteEcho> {
        val request = QuotedOperation.Request()
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<RouteEcho>(typeName = "RouteEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun percent(

    ): ApiOperationResult<RouteEcho> {
        val request = PercentOperation.Request()
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<RouteEcho>(typeName = "RouteEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun wildcards(

    ): ApiOperationResult<RouteEcho> {
        val request = WildcardsOperation.Request()
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<RouteEcho>(typeName = "RouteEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun batch(

    ): ApiOperationResult<RouteEcho> {
        val request = BatchOperation.Request()
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<RouteEcho>(typeName = "RouteEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun upper(

    ): ApiOperationResult<RouteEcho> {
        val request = UpperOperation.Request()
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<RouteEcho>(typeName = "RouteEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun lower(

    ): ApiOperationResult<RouteEcho> {
        val request = LowerOperation.Request()
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<RouteEcho>(typeName = "RouteEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun hyphen(
        userId: String,
    ): ApiOperationResult<RouteEcho> {
        val request = HyphenOperation.Request(userId = userId)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<RouteEcho>(typeName = "RouteEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun symbols(
        groupId: String,
    ): ApiOperationResult<RouteEcho> {
        val request = SymbolsOperation.Request(groupId = groupId)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<RouteEcho>(typeName = "RouteEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }
}
