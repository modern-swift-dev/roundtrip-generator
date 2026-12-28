// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.wire.wire.parameters

import com.example.wire.GeneratedResponse
import kotlinx.coroutines.flow.Flow
import org.springframework.context.annotation.Fallback
import org.springframework.http.HttpStatus
import org.springframework.stereotype.Service
import org.springframework.web.server.ResponseStatusException

interface WireParametersService {
    suspend fun valuesInPath(request: WireParametersValuesInPathRequest): GeneratedResponse<String>

    suspend fun valuesInQuery(request: WireParametersValuesInQueryRequest): GeneratedResponse<String>

    suspend fun valuesInOptionalQuery(request: WireParametersValuesInOptionalQueryRequest): GeneratedResponse<String>

    suspend fun valuesInHeader(request: WireParametersValuesInHeaderRequest): GeneratedResponse<String>

    suspend fun valuesInOptionalHeader(request: WireParametersValuesInOptionalHeaderRequest): GeneratedResponse<String>

    suspend fun valuesInCookie(request: WireParametersValuesInCookieRequest): GeneratedResponse<String>

    suspend fun valuesInOptionalCookie(request: WireParametersValuesInOptionalCookieRequest): GeneratedResponse<String>

    suspend fun uint(request: WireParametersUintRequest): GeneratedResponse<String>

    suspend fun uintList(request: WireParametersUintListRequest): GeneratedResponse<String>

    suspend fun uint16(request: WireParametersUint16Request): GeneratedResponse<String>

    suspend fun uint16List(request: WireParametersUint16ListRequest): GeneratedResponse<String>

    suspend fun uint32(request: WireParametersUint32Request): GeneratedResponse<String>

    suspend fun uint32List(request: WireParametersUint32ListRequest): GeneratedResponse<String>

    suspend fun uint64(request: WireParametersUint64Request): GeneratedResponse<String>

    suspend fun uint64List(request: WireParametersUint64ListRequest): GeneratedResponse<String>

    suspend fun defaults(request: WireParametersDefaultsRequest): GeneratedResponse<String>

    suspend fun text(request: WireParametersTextRequest): GeneratedResponse<String>

    suspend fun choice(request: WireParametersChoiceRequest): GeneratedResponse<String>

    suspend fun channel(
        request: WireParametersChannelRequest,
        incoming: Flow<WireParametersChannelClientMessage>,
    ): Flow<WireParametersChannelServerMessage>
}

@Fallback
@Service
class NotImplementedWireParametersService : WireParametersService {
    override suspend fun valuesInPath(request: WireParametersValuesInPathRequest): GeneratedResponse<String> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun valuesInQuery(request: WireParametersValuesInQueryRequest): GeneratedResponse<String> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun valuesInOptionalQuery(request: WireParametersValuesInOptionalQueryRequest): GeneratedResponse<String> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun valuesInHeader(request: WireParametersValuesInHeaderRequest): GeneratedResponse<String> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun valuesInOptionalHeader(request: WireParametersValuesInOptionalHeaderRequest): GeneratedResponse<String> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun valuesInCookie(request: WireParametersValuesInCookieRequest): GeneratedResponse<String> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun valuesInOptionalCookie(request: WireParametersValuesInOptionalCookieRequest): GeneratedResponse<String> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun uint(request: WireParametersUintRequest): GeneratedResponse<String> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun uintList(request: WireParametersUintListRequest): GeneratedResponse<String> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun uint16(request: WireParametersUint16Request): GeneratedResponse<String> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun uint16List(request: WireParametersUint16ListRequest): GeneratedResponse<String> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun uint32(request: WireParametersUint32Request): GeneratedResponse<String> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun uint32List(request: WireParametersUint32ListRequest): GeneratedResponse<String> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun uint64(request: WireParametersUint64Request): GeneratedResponse<String> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun uint64List(request: WireParametersUint64ListRequest): GeneratedResponse<String> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun defaults(request: WireParametersDefaultsRequest): GeneratedResponse<String> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun text(request: WireParametersTextRequest): GeneratedResponse<String> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun choice(request: WireParametersChoiceRequest): GeneratedResponse<String> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun channel(
        request: WireParametersChannelRequest,
        incoming: Flow<WireParametersChannelClientMessage>,
    ): Flow<WireParametersChannelServerMessage> = throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)
}
