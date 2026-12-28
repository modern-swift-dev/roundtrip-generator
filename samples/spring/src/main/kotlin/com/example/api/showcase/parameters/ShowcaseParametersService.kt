// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.showcase.parameters

import com.example.api.GeneratedResponse
import com.example.api.showcase.parameters.models.DateEcho
import com.example.api.showcase.parameters.models.TimeEcho
import com.example.api.showcase.parameters.models.ValueEcho
import kotlinx.coroutines.flow.Flow
import org.springframework.context.annotation.Fallback
import org.springframework.http.HttpStatus
import org.springframework.stereotype.Service
import org.springframework.web.server.ResponseStatusException

interface ShowcaseParametersService {
    suspend fun echoDates(request: ShowcaseParametersEchoDatesRequest): GeneratedResponse<DateEcho>

    suspend fun echoValues(request: ShowcaseParametersEchoValuesRequest): GeneratedResponse<ValueEcho>

    suspend fun echoTimes(request: ShowcaseParametersEchoTimesRequest): GeneratedResponse<TimeEcho>

    suspend fun echoNames(request: ShowcaseParametersEchoNamesRequest): GeneratedResponse<Flow<ShowcaseParametersEchoNamesEvent>>

    suspend fun echoParts(request: ShowcaseParametersEchoPartsRequest): GeneratedResponse<List<String>>
}

@Fallback
@Service
class NotImplementedShowcaseParametersService : ShowcaseParametersService {
    override suspend fun echoDates(request: ShowcaseParametersEchoDatesRequest): GeneratedResponse<DateEcho> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun echoValues(request: ShowcaseParametersEchoValuesRequest): GeneratedResponse<ValueEcho> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun echoTimes(request: ShowcaseParametersEchoTimesRequest): GeneratedResponse<TimeEcho> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun echoNames(request: ShowcaseParametersEchoNamesRequest): GeneratedResponse<Flow<ShowcaseParametersEchoNamesEvent>> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun echoParts(request: ShowcaseParametersEchoPartsRequest): GeneratedResponse<List<String>> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)
}
