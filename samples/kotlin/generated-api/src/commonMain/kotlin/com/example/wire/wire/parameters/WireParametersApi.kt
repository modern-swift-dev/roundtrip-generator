// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.wire.wire.parameters

import com.example.api.ApiOperationResult
import com.example.api.ApiResponse
import com.example.api.ApiResponseType
import com.example.api.MessageChannel
import com.example.api.RestClient
import com.rickclephas.kmp.nativecoroutines.NativeCoroutines
import kotlinx.serialization.serializer
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName

@ObjCName("WireWireParametersApi")
interface WireParametersApi {
    @NativeCoroutines
    suspend fun valuesInPath(request: ValuesInPathOperation.Request): ApiOperationResult<String>

    @NativeCoroutines
    suspend fun valuesInQuery(request: ValuesInQueryOperation.Request): ApiOperationResult<String>

    @NativeCoroutines
    suspend fun valuesInOptionalQuery(request: ValuesInOptionalQueryOperation.Request): ApiOperationResult<String>

    @NativeCoroutines
    suspend fun valuesInHeader(request: ValuesInHeaderOperation.Request): ApiOperationResult<String>

    @NativeCoroutines
    suspend fun valuesInOptionalHeader(request: ValuesInOptionalHeaderOperation.Request): ApiOperationResult<String>

    @NativeCoroutines
    suspend fun valuesInCookie(request: ValuesInCookieOperation.Request): ApiOperationResult<String>

    @NativeCoroutines
    suspend fun valuesInOptionalCookie(request: ValuesInOptionalCookieOperation.Request): ApiOperationResult<String>

    @NativeCoroutines
    suspend fun uint(request: UintOperation.Request): ApiOperationResult<String>

    @NativeCoroutines
    suspend fun uintList(request: UintListOperation.Request): ApiOperationResult<String>

    @NativeCoroutines
    suspend fun uint16(request: Uint16Operation.Request): ApiOperationResult<String>

    @NativeCoroutines
    suspend fun uint16List(request: Uint16ListOperation.Request): ApiOperationResult<String>

    @NativeCoroutines
    suspend fun uint32(request: Uint32Operation.Request): ApiOperationResult<String>

    @NativeCoroutines
    suspend fun uint32List(request: Uint32ListOperation.Request): ApiOperationResult<String>

    @NativeCoroutines
    suspend fun uint64(request: Uint64Operation.Request): ApiOperationResult<String>

    @NativeCoroutines
    suspend fun uint64List(request: Uint64ListOperation.Request): ApiOperationResult<String>

    @NativeCoroutines
    suspend fun defaults(request: DefaultsOperation.Request): ApiOperationResult<String>

    @NativeCoroutines
    suspend fun text(request: TextOperation.Request): ApiOperationResult<String>

    @NativeCoroutines
    suspend fun choice(request: ChoiceOperation.Request): ApiOperationResult<String>

    @NativeCoroutines
    suspend fun channel(
        request: ChannelOperation.Request,
    ): MessageChannel<ChannelOperation.ClientMessage, ChannelOperation.ServerMessage>
}


@ObjCName("WireWireParametersApiService")
class WireParametersApiService(
    private val client: RestClient,
) : WireParametersApi {
    override suspend fun valuesInPath(request: ValuesInPathOperation.Request): ApiOperationResult<String> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<String>(typeName = "String", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun valuesInQuery(request: ValuesInQueryOperation.Request): ApiOperationResult<String> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<String>(typeName = "String", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun valuesInOptionalQuery(request: ValuesInOptionalQueryOperation.Request): ApiOperationResult<String> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<String>(typeName = "String", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun valuesInHeader(request: ValuesInHeaderOperation.Request): ApiOperationResult<String> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<String>(typeName = "String", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun valuesInOptionalHeader(request: ValuesInOptionalHeaderOperation.Request): ApiOperationResult<String> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<String>(typeName = "String", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun valuesInCookie(request: ValuesInCookieOperation.Request): ApiOperationResult<String> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<String>(typeName = "String", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun valuesInOptionalCookie(request: ValuesInOptionalCookieOperation.Request): ApiOperationResult<String> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<String>(typeName = "String", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun uint(request: UintOperation.Request): ApiOperationResult<String> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<String>(typeName = "String", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun uintList(request: UintListOperation.Request): ApiOperationResult<String> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<String>(typeName = "String", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun uint16(request: Uint16Operation.Request): ApiOperationResult<String> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<String>(typeName = "String", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun uint16List(request: Uint16ListOperation.Request): ApiOperationResult<String> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<String>(typeName = "String", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun uint32(request: Uint32Operation.Request): ApiOperationResult<String> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<String>(typeName = "String", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun uint32List(request: Uint32ListOperation.Request): ApiOperationResult<String> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<String>(typeName = "String", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun uint64(request: Uint64Operation.Request): ApiOperationResult<String> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<String>(typeName = "String", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun uint64List(request: Uint64ListOperation.Request): ApiOperationResult<String> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<String>(typeName = "String", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun defaults(request: DefaultsOperation.Request): ApiOperationResult<String> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<String>(typeName = "String", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun text(request: TextOperation.Request): ApiOperationResult<String> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<String>(typeName = "String", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun choice(request: ChoiceOperation.Request): ApiOperationResult<String> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<String>(typeName = "String", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun channel(
        request: ChannelOperation.Request,
    ): MessageChannel<ChannelOperation.ClientMessage, ChannelOperation.ServerMessage> {
        return client.messageChannel(
            request = request,
            validStatusCodes = setOf(101),
            clientMessageSerializer = ChannelOperation.ClientMessage.serializer(),
            serverMessageSerializer = ChannelOperation.ServerMessage.serializer(),
        )
    }
}
