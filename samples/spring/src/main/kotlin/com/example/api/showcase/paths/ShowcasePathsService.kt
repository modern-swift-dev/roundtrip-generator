// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.showcase.paths

import com.example.api.GeneratedResponse
import com.example.api.showcase.routes.models.RouteEcho
import org.springframework.context.annotation.Fallback
import org.springframework.http.HttpStatus
import org.springframework.stereotype.Service
import org.springframework.web.server.ResponseStatusException

interface ShowcasePathsService {
    suspend fun plain(request: ShowcasePathsPlainRequest): GeneratedResponse<RouteEcho>

    suspend fun encoded(request: ShowcasePathsEncodedRequest): GeneratedResponse<RouteEcho>

    suspend fun punctuation(request: ShowcasePathsPunctuationRequest): GeneratedResponse<RouteEcho>

    suspend fun punctuationEncoded(request: ShowcasePathsPunctuationEncodedRequest): GeneratedResponse<RouteEcho>

    suspend fun reserved(request: ShowcasePathsReservedRequest): GeneratedResponse<RouteEcho>

    suspend fun quoted(request: ShowcasePathsQuotedRequest): GeneratedResponse<RouteEcho>

    suspend fun percent(request: ShowcasePathsPercentRequest): GeneratedResponse<RouteEcho>

    suspend fun wildcards(request: ShowcasePathsWildcardsRequest): GeneratedResponse<RouteEcho>

    suspend fun batch(request: ShowcasePathsBatchRequest): GeneratedResponse<RouteEcho>

    suspend fun upper(request: ShowcasePathsUpperRequest): GeneratedResponse<RouteEcho>

    suspend fun lower(request: ShowcasePathsLowerRequest): GeneratedResponse<RouteEcho>

    suspend fun hyphen(request: ShowcasePathsHyphenRequest): GeneratedResponse<RouteEcho>

    suspend fun symbols(request: ShowcasePathsSymbolsRequest): GeneratedResponse<RouteEcho>
}

@Fallback
@Service
class NotImplementedShowcasePathsService : ShowcasePathsService {
    override suspend fun plain(request: ShowcasePathsPlainRequest): GeneratedResponse<RouteEcho> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun encoded(request: ShowcasePathsEncodedRequest): GeneratedResponse<RouteEcho> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun punctuation(request: ShowcasePathsPunctuationRequest): GeneratedResponse<RouteEcho> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun punctuationEncoded(request: ShowcasePathsPunctuationEncodedRequest): GeneratedResponse<RouteEcho> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun reserved(request: ShowcasePathsReservedRequest): GeneratedResponse<RouteEcho> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun quoted(request: ShowcasePathsQuotedRequest): GeneratedResponse<RouteEcho> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun percent(request: ShowcasePathsPercentRequest): GeneratedResponse<RouteEcho> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun wildcards(request: ShowcasePathsWildcardsRequest): GeneratedResponse<RouteEcho> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun batch(request: ShowcasePathsBatchRequest): GeneratedResponse<RouteEcho> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun upper(request: ShowcasePathsUpperRequest): GeneratedResponse<RouteEcho> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun lower(request: ShowcasePathsLowerRequest): GeneratedResponse<RouteEcho> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun hyphen(request: ShowcasePathsHyphenRequest): GeneratedResponse<RouteEcho> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun symbols(request: ShowcasePathsSymbolsRequest): GeneratedResponse<RouteEcho> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)
}
