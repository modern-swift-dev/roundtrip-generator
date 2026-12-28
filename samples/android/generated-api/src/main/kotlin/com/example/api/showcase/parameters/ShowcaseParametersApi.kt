// Generated code. Do not edit. Generator: KotlinAndroidApiGenerator.
package com.example.api.showcase.parameters

import com.example.api.ApiOperationResult
import com.example.api.ApiRequest
import com.example.api.ApiRequestConvertible
import com.example.api.ApiRequestPath
import com.example.api.ApiResponse
import com.example.api.ApiResponseType
import com.example.api.RestClient
import com.example.api.apiBodySerializer
import com.example.api.showcase.parameters.models.DateEcho
import com.example.api.showcase.parameters.models.TimeEcho
import com.example.api.showcase.parameters.models.ValueEcho
import com.example.api.showcase.shared.SampleVisibility
import com.example.api.toApiFormValue
import com.example.api.toApiPathSegment
import com.example.api.toCookieHeader
import kotlinx.datetime.LocalDate
import kotlinx.datetime.LocalTime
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

    suspend fun echoValues(
        pathNumbers: List<Long>,
        count: Int,
        signed: Int? = null,
        unsigned: UInt? = null,
        wide: ULong? = null,
        whole: Long? = null,
        flag: Boolean? = null,
        visibility: SampleVisibility? = null,
        text: String? = null,
        filterName: String? = null,
        numbers: List<Long>? = null,
        unsignedNumbers: List<UInt>? = null,
        texts: List<String>? = null,
        defaulted: List<String>? = listOf("a", "b"),
        headerNumber: Int? = null,
        headerText: String? = null,
        headerNumbers: List<Long>? = null,
        headerTexts: List<String>? = null,
        cookieNumber: Int? = null,
        cookieNumbers: List<Long>? = null,
    ): ApiOperationResult<ValueEcho>

    suspend fun echoTimes(
        pathTime: LocalTime,
        queryTime: LocalTime,
        headerTime: LocalTime,
        cookieTime: LocalTime? = null,
        body: TimeEcho,
    ): ApiOperationResult<TimeEcho>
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

    override suspend fun echoValues(
        pathNumbers: List<Long>,
        count: Int,
        signed: Int?,
        unsigned: UInt?,
        wide: ULong?,
        whole: Long?,
        flag: Boolean?,
        visibility: SampleVisibility?,
        text: String?,
        filterName: String?,
        numbers: List<Long>?,
        unsignedNumbers: List<UInt>?,
        texts: List<String>?,
        defaulted: List<String>?,
        headerNumber: Int?,
        headerText: String?,
        headerNumbers: List<Long>?,
        headerTexts: List<String>?,
        cookieNumber: Int?,
        cookieNumbers: List<Long>?,
    ): ApiOperationResult<ValueEcho> {
        val request = EchoValuesOperation.Request(pathNumbers = pathNumbers, count = count, signed = signed, unsigned = unsigned, wide = wide, whole = whole, flag = flag, visibility = visibility, text = text, filterName = filterName, numbers = numbers, unsignedNumbers = unsignedNumbers, texts = texts, defaulted = defaulted, headerNumber = headerNumber, headerText = headerText, headerNumbers = headerNumbers, headerTexts = headerTexts, cookieNumber = cookieNumber, cookieNumbers = cookieNumbers)
        return client.execute(
            request = request,
            responseType = ApiResponseType<ValueEcho>(typeName = "ValueEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }

    override suspend fun echoTimes(
        pathTime: LocalTime,
        queryTime: LocalTime,
        headerTime: LocalTime,
        cookieTime: LocalTime?,
        body: TimeEcho,
    ): ApiOperationResult<TimeEcho> {
        val request = EchoTimesOperation.Request(pathTime = pathTime, queryTime = queryTime, headerTime = headerTime, cookieTime = cookieTime, body = body)
        return client.execute(
            request = request,
            responseType = ApiResponseType<TimeEcho>(typeName = "TimeEcho", mimeType = "application/json", serializer = serializer()),
            validStatusCodes = setOf(200),
        )
    }
}
