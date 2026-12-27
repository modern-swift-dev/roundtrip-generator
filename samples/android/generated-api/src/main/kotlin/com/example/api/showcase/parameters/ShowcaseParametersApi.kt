// Generated code. Do not edit.
package com.example.api.showcase.parameters

import com.example.api.ApiOperationResult
import com.example.api.ApiRequest
import com.example.api.ApiRequestConvertible
import com.example.api.ApiRequestPath
import com.example.api.ApiResponse
import com.example.api.ApiResponseType
import com.example.api.RestClient
import com.example.api.showcase.parameters.models.DateEcho
import com.example.api.toApiFormValue
import com.example.api.toApiPathSegment
import com.example.api.toCookieHeader
import kotlinx.datetime.LocalDate
import kotlinx.serialization.serializer
import kotlin.time.Instant

interface ShowcaseParametersApi {
    suspend fun echoDates(
        pathDay: LocalDate,
        pathInstant: Instant,
        queryDay: LocalDate,
        queryInstant: Instant? = null,
        headerDay: LocalDate? = null,
        headerInstant: Instant,
        cookieDay: LocalDate,
        cookieInstant: Instant? = null,
    ): ApiOperationResult<DateEcho>
}


class ShowcaseParametersApiService(
    private val client: RestClient,
) : ShowcaseParametersApi {
    override suspend fun echoDates(
        pathDay: LocalDate,
        pathInstant: Instant,
        queryDay: LocalDate,
        queryInstant: Instant?,
        headerDay: LocalDate?,
        headerInstant: Instant,
        cookieDay: LocalDate,
        cookieInstant: Instant?,
    ): ApiOperationResult<DateEcho> {
        val request = EchoDatesOperation.Request(pathDay = pathDay, pathInstant = pathInstant, queryDay = queryDay, queryInstant = queryInstant, headerDay = headerDay, headerInstant = headerInstant, cookieDay = cookieDay, cookieInstant = cookieInstant)
        return client.execute(
            request = request,
            responseType = ApiResponseType<DateEcho>(typeName = "DateEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }
}
