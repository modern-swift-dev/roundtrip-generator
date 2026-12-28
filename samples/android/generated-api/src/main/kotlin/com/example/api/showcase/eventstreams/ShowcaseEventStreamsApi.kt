// Generated code. Do not edit. Generator: KotlinAndroidApiGenerator.
package com.example.api.showcase.eventstreams

import com.example.api.ApiOperationResult
import com.example.api.ApiRequest
import com.example.api.ApiRequestConvertible
import com.example.api.ApiRequestPath
import com.example.api.ApiResponse
import com.example.api.ApiResponseType
import com.example.api.RestClient
import com.example.api.StreamMessage
import com.example.api.apiBodySerializer
import com.example.api.showcase.eventstreams.models.ReportRequest
import com.example.api.toApiFormValue
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.emitAll
import kotlinx.coroutines.flow.flow
import kotlinx.coroutines.flow.map

interface ShowcaseEventStreamsApi {
    fun watchNotifications(
        channel: String? = null,
        lastEventId: String? = null,
    ): Flow<StreamMessage<WatchNotificationsOperation.Event>>

    fun generateReport(
        apiKey: String? = null,
        body: ReportRequest,
    ): Flow<GenerateReportOperation.Event>
}


class ShowcaseEventStreamsApiService(
    private val client: RestClient,
) : ShowcaseEventStreamsApi {
    override fun watchNotifications(
        channel: String?,
        lastEventId: String?,
    ): Flow<StreamMessage<WatchNotificationsOperation.Event>> =
        flow {
            val request = WatchNotificationsOperation.Request(channel = channel, lastEventId = lastEventId)
            val messages =
                this@ShowcaseEventStreamsApiService.client.stream(
                    request = request,
                    events = WatchNotificationsOperation.Event.streamEvents,
                    validStatusCodes = setOf(200),
                )
            emitAll(messages)
        }

    override fun generateReport(
        apiKey: String?,
        body: ReportRequest,
    ): Flow<GenerateReportOperation.Event> =
        flow {
            val request = GenerateReportOperation.Request(apiKey = apiKey, body = body)
            val adaptedRequest = request.copy(apiKey = request.apiKey?.takeIf { it.isNotBlank() } ?: this@ShowcaseEventStreamsApiService.client.requireApiKey())
            val messages =
                this@ShowcaseEventStreamsApiService.client.stream(
                    request = adaptedRequest,
                    events = GenerateReportOperation.Event.streamEvents,
                    validStatusCodes = setOf(200),
                )
            emitAll(messages.map { it.event })
        }
}
