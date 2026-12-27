// Generated code. Do not edit. Generator: KotlinApiGenerator.
package com.example.api.showcase.parameters

import com.example.api.ApiOperationResult
import com.example.api.ApiResponse
import com.example.api.ApiResponseType
import com.example.api.RestClient
import com.example.api.showcase.parameters.models.DateEcho
import com.example.api.showcase.parameters.models.TimeEcho
import com.example.api.showcase.parameters.models.ValueEcho
import com.example.api.showcase.shared.SampleVisibility
import com.rickclephas.kmp.nativecoroutines.NativeCoroutines
import kotlinx.serialization.serializer

interface ShowcaseParametersApi {
    @NativeCoroutines
    suspend fun echoDates(request: EchoDatesOperation.Request): ApiOperationResult<DateEcho>

    @NativeCoroutines
    suspend fun echoValues(request: EchoValuesOperation.Request): ApiOperationResult<ValueEcho>

    @NativeCoroutines
    suspend fun echoTimes(request: EchoTimesOperation.Request): ApiOperationResult<TimeEcho>
}


class ShowcaseParametersApiService(
    private val client: RestClient,
) : ShowcaseParametersApi {
    override suspend fun echoDates(request: EchoDatesOperation.Request): ApiOperationResult<DateEcho> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<DateEcho>(typeName = "DateEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun echoValues(request: EchoValuesOperation.Request): ApiOperationResult<ValueEcho> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<ValueEcho>(typeName = "ValueEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun echoTimes(request: EchoTimesOperation.Request): ApiOperationResult<TimeEcho> {
        return client.execute(
            request = request,
            responseType = ApiResponseType<TimeEcho>(typeName = "TimeEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }
}
