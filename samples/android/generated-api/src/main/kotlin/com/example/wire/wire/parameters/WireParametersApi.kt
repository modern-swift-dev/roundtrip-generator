// Generated code. Do not edit. Generator: KotlinAndroidApiGenerator.
package com.example.wire.wire.parameters

import com.example.api.ApiOperationResult
import com.example.api.ApiRequest
import com.example.api.ApiRequestConvertible
import com.example.api.ApiRequestPath
import com.example.api.ApiResponse
import com.example.api.ApiResponseType
import com.example.api.MessageChannel
import com.example.api.RestClient
import com.example.api.toApiFormValue
import com.example.api.toApiPathSegment
import com.example.api.toCookieHeader
import com.example.wire.wire.parameters.models.Choice
import kotlinx.serialization.serializer

interface WireParametersApi {
    suspend fun valuesInPath(
        values: String,
        cookies: String,
    ): ApiOperationResult<String>

    suspend fun valuesInQuery(
        values: String,
        cookies: List<String>? = null,
    ): ApiOperationResult<String>

    suspend fun valuesInOptionalQuery(
        values: List<String>? = null,
        cookies: String,
    ): ApiOperationResult<String>

    suspend fun valuesInHeader(
        values: String,
        cookies: String? = null,
    ): ApiOperationResult<String>

    suspend fun valuesInOptionalHeader(
        values: String? = null,
        cookies: String,
    ): ApiOperationResult<String>

    suspend fun valuesInCookie(
        values: String,
        cookies: String? = null,
    ): ApiOperationResult<String>

    suspend fun valuesInOptionalCookie(
        values: String? = null,
        cookies: String,
    ): ApiOperationResult<String>

    suspend fun uint(
        inPath: ULong,
        inQuery: ULong,
        xInHeader: ULong,
        inCookie: ULong,
    ): ApiOperationResult<String>

    suspend fun uintList(
        inPath: List<ULong>,
        inQuery: List<ULong>,
        xInHeader: List<ULong>,
        inCookie: List<ULong>,
    ): ApiOperationResult<String>

    suspend fun uint16(
        inPath: UShort,
        inQuery: UShort,
        xInHeader: UShort,
        inCookie: UShort,
    ): ApiOperationResult<String>

    suspend fun uint16List(
        inPath: List<UShort>,
        inQuery: List<UShort>,
        xInHeader: List<UShort>,
        inCookie: List<UShort>,
    ): ApiOperationResult<String>

    suspend fun uint32(
        inPath: UInt,
        inQuery: UInt,
        xInHeader: UInt,
        inCookie: UInt,
    ): ApiOperationResult<String>

    suspend fun uint32List(
        inPath: List<UInt>,
        inQuery: List<UInt>,
        xInHeader: List<UInt>,
        inCookie: List<UInt>,
    ): ApiOperationResult<String>

    suspend fun uint64(
        inPath: ULong,
        inQuery: ULong,
        xInHeader: ULong,
        inCookie: ULong,
    ): ApiOperationResult<String>

    suspend fun uint64List(
        inPath: List<ULong>,
        inQuery: List<ULong>,
        xInHeader: List<ULong>,
        inCookie: List<ULong>,
    ): ApiOperationResult<String>

    suspend fun defaults(
        optional: ULong? = null,
        optionalList: List<ULong>? = null,
        defaulted: UInt = 4000000000u,
        defaultedList: List<ULong> = listOf(1uL, 18446744073709551615uL),
        defaultedInt: Long = 5000000000L,
        defaultedInts: List<Long> = listOf(Long.MIN_VALUE, 9223372036854775807L),
    ): ApiOperationResult<String>

    suspend fun text(
        text: String,
    ): ApiOperationResult<String>

    suspend fun choice(
        choice: Choice,
    ): ApiOperationResult<String>

    suspend fun channel(
        text: String,
        ids: List<ULong>,
    ): MessageChannel<ChannelOperation.ClientMessage, ChannelOperation.ServerMessage>
}


class WireParametersApiService(
    private val client: RestClient,
) : WireParametersApi {
    override suspend fun valuesInPath(
        values: String,
        cookies: String,
    ): ApiOperationResult<String> {
        val request = ValuesInPathOperation.Request(values = values, cookies = cookies)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<String>(typeName = "String", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun valuesInQuery(
        values: String,
        cookies: List<String>?,
    ): ApiOperationResult<String> {
        val request = ValuesInQueryOperation.Request(values = values, cookies = cookies)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<String>(typeName = "String", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun valuesInOptionalQuery(
        values: List<String>?,
        cookies: String,
    ): ApiOperationResult<String> {
        val request = ValuesInOptionalQueryOperation.Request(values = values, cookies = cookies)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<String>(typeName = "String", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun valuesInHeader(
        values: String,
        cookies: String?,
    ): ApiOperationResult<String> {
        val request = ValuesInHeaderOperation.Request(values = values, cookies = cookies)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<String>(typeName = "String", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun valuesInOptionalHeader(
        values: String?,
        cookies: String,
    ): ApiOperationResult<String> {
        val request = ValuesInOptionalHeaderOperation.Request(values = values, cookies = cookies)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<String>(typeName = "String", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun valuesInCookie(
        values: String,
        cookies: String?,
    ): ApiOperationResult<String> {
        val request = ValuesInCookieOperation.Request(values = values, cookies = cookies)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<String>(typeName = "String", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun valuesInOptionalCookie(
        values: String?,
        cookies: String,
    ): ApiOperationResult<String> {
        val request = ValuesInOptionalCookieOperation.Request(values = values, cookies = cookies)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<String>(typeName = "String", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun uint(
        inPath: ULong,
        inQuery: ULong,
        xInHeader: ULong,
        inCookie: ULong,
    ): ApiOperationResult<String> {
        val request = UintOperation.Request(inPath = inPath, inQuery = inQuery, xInHeader = xInHeader, inCookie = inCookie)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<String>(typeName = "String", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun uintList(
        inPath: List<ULong>,
        inQuery: List<ULong>,
        xInHeader: List<ULong>,
        inCookie: List<ULong>,
    ): ApiOperationResult<String> {
        val request = UintListOperation.Request(inPath = inPath, inQuery = inQuery, xInHeader = xInHeader, inCookie = inCookie)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<String>(typeName = "String", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun uint16(
        inPath: UShort,
        inQuery: UShort,
        xInHeader: UShort,
        inCookie: UShort,
    ): ApiOperationResult<String> {
        val request = Uint16Operation.Request(inPath = inPath, inQuery = inQuery, xInHeader = xInHeader, inCookie = inCookie)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<String>(typeName = "String", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun uint16List(
        inPath: List<UShort>,
        inQuery: List<UShort>,
        xInHeader: List<UShort>,
        inCookie: List<UShort>,
    ): ApiOperationResult<String> {
        val request = Uint16ListOperation.Request(inPath = inPath, inQuery = inQuery, xInHeader = xInHeader, inCookie = inCookie)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<String>(typeName = "String", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun uint32(
        inPath: UInt,
        inQuery: UInt,
        xInHeader: UInt,
        inCookie: UInt,
    ): ApiOperationResult<String> {
        val request = Uint32Operation.Request(inPath = inPath, inQuery = inQuery, xInHeader = xInHeader, inCookie = inCookie)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<String>(typeName = "String", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun uint32List(
        inPath: List<UInt>,
        inQuery: List<UInt>,
        xInHeader: List<UInt>,
        inCookie: List<UInt>,
    ): ApiOperationResult<String> {
        val request = Uint32ListOperation.Request(inPath = inPath, inQuery = inQuery, xInHeader = xInHeader, inCookie = inCookie)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<String>(typeName = "String", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun uint64(
        inPath: ULong,
        inQuery: ULong,
        xInHeader: ULong,
        inCookie: ULong,
    ): ApiOperationResult<String> {
        val request = Uint64Operation.Request(inPath = inPath, inQuery = inQuery, xInHeader = xInHeader, inCookie = inCookie)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<String>(typeName = "String", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun uint64List(
        inPath: List<ULong>,
        inQuery: List<ULong>,
        xInHeader: List<ULong>,
        inCookie: List<ULong>,
    ): ApiOperationResult<String> {
        val request = Uint64ListOperation.Request(inPath = inPath, inQuery = inQuery, xInHeader = xInHeader, inCookie = inCookie)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<String>(typeName = "String", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun defaults(
        optional: ULong?,
        optionalList: List<ULong>?,
        defaulted: UInt,
        defaultedList: List<ULong>,
        defaultedInt: Long,
        defaultedInts: List<Long>,
    ): ApiOperationResult<String> {
        val request = DefaultsOperation.Request(optional = optional, optionalList = optionalList, defaulted = defaulted, defaultedList = defaultedList, defaultedInt = defaultedInt, defaultedInts = defaultedInts)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<String>(typeName = "String", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun text(
        text: String,
    ): ApiOperationResult<String> {
        val request = TextOperation.Request(text = text)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<String>(typeName = "String", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun choice(
        choice: Choice,
    ): ApiOperationResult<String> {
        val request = ChoiceOperation.Request(choice = choice)
        return this.client.execute(
            request = request,
            responseType = ApiResponseType<String>(typeName = "String", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun channel(
        text: String,
        ids: List<ULong>,
    ): MessageChannel<ChannelOperation.ClientMessage, ChannelOperation.ServerMessage> {
        val request = ChannelOperation.Request(text = text, ids = ids)
        return this.client.messageChannel(
            request = request,
            validStatusCodes = setOf(101),
            clientMessageSerializer = ChannelOperation.ClientMessage.serializer(),
            serverMessageSerializer = ChannelOperation.ServerMessage.serializer(),
        )
    }
}
