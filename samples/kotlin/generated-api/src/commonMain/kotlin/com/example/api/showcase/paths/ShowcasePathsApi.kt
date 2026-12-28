// Generated code. Do not edit. Generator: KotlinApiGenerator.
package com.example.api.showcase.paths

import com.example.api.ApiOperationResult
import com.example.api.ApiResponse
import com.example.api.ApiResponseType
import com.example.api.RestClient
import com.example.api.showcase.routes.models.RouteEcho
import com.rickclephas.kmp.nativecoroutines.NativeCoroutines
import kotlinx.serialization.serializer

interface ShowcasePathsApi {
    @NativeCoroutines
    suspend fun plain(request: PlainOperation.Request): ApiOperationResult<RouteEcho>

    @NativeCoroutines
    suspend fun encoded(request: EncodedOperation.Request): ApiOperationResult<RouteEcho>

    @NativeCoroutines
    suspend fun punctuation(request: PunctuationOperation.Request): ApiOperationResult<RouteEcho>

    @NativeCoroutines
    suspend fun punctuationEncoded(request: PunctuationEncodedOperation.Request): ApiOperationResult<RouteEcho>

    @NativeCoroutines
    suspend fun reserved(request: ReservedOperation.Request): ApiOperationResult<RouteEcho>

    @NativeCoroutines
    suspend fun quoted(request: QuotedOperation.Request): ApiOperationResult<RouteEcho>

    @NativeCoroutines
    suspend fun percent(request: PercentOperation.Request): ApiOperationResult<RouteEcho>

    @NativeCoroutines
    suspend fun wildcards(request: WildcardsOperation.Request): ApiOperationResult<RouteEcho>

    @NativeCoroutines
    suspend fun batch(request: BatchOperation.Request): ApiOperationResult<RouteEcho>

    @NativeCoroutines
    suspend fun upper(request: UpperOperation.Request): ApiOperationResult<RouteEcho>

    @NativeCoroutines
    suspend fun lower(request: LowerOperation.Request): ApiOperationResult<RouteEcho>

    @NativeCoroutines
    suspend fun hyphen(request: HyphenOperation.Request): ApiOperationResult<RouteEcho>

    @NativeCoroutines
    suspend fun symbols(request: SymbolsOperation.Request): ApiOperationResult<RouteEcho>
}


class ShowcasePathsApiService(
    private val client: RestClient,
) : ShowcasePathsApi {
    override suspend fun plain(request: PlainOperation.Request): ApiOperationResult<RouteEcho> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<RouteEcho>(typeName = "RouteEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun encoded(request: EncodedOperation.Request): ApiOperationResult<RouteEcho> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<RouteEcho>(typeName = "RouteEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun punctuation(request: PunctuationOperation.Request): ApiOperationResult<RouteEcho> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<RouteEcho>(typeName = "RouteEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun punctuationEncoded(request: PunctuationEncodedOperation.Request): ApiOperationResult<RouteEcho> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<RouteEcho>(typeName = "RouteEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun reserved(request: ReservedOperation.Request): ApiOperationResult<RouteEcho> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<RouteEcho>(typeName = "RouteEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun quoted(request: QuotedOperation.Request): ApiOperationResult<RouteEcho> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<RouteEcho>(typeName = "RouteEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun percent(request: PercentOperation.Request): ApiOperationResult<RouteEcho> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<RouteEcho>(typeName = "RouteEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun wildcards(request: WildcardsOperation.Request): ApiOperationResult<RouteEcho> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<RouteEcho>(typeName = "RouteEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun batch(request: BatchOperation.Request): ApiOperationResult<RouteEcho> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<RouteEcho>(typeName = "RouteEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun upper(request: UpperOperation.Request): ApiOperationResult<RouteEcho> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<RouteEcho>(typeName = "RouteEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun lower(request: LowerOperation.Request): ApiOperationResult<RouteEcho> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<RouteEcho>(typeName = "RouteEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun hyphen(request: HyphenOperation.Request): ApiOperationResult<RouteEcho> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<RouteEcho>(typeName = "RouteEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun symbols(request: SymbolsOperation.Request): ApiOperationResult<RouteEcho> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<RouteEcho>(typeName = "RouteEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }
}
