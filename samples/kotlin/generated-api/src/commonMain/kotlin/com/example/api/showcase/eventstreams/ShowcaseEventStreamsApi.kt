// Generated code. Do not edit. Generator: KotlinApiGenerator.
package com.example.api.showcase.eventstreams

import com.example.api.ApiOperationResult
import com.example.api.ApiResponse
import com.example.api.ApiResponseType
import com.example.api.RestClient
import com.example.api.StreamMessage
import com.rickclephas.kmp.nativecoroutines.NativeCoroutines
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.emitAll
import kotlinx.coroutines.flow.flow
import kotlinx.coroutines.flow.map

interface ShowcaseEventStreamsApi {
    @NativeCoroutines
    fun watchNotifications(
        request: WatchNotificationsOperation.Request,
    ): Flow<StreamMessage<WatchNotificationsOperation.Event>>

    @NativeCoroutines
    fun generateReport(request: GenerateReportOperation.Request): Flow<GenerateReportOperation.Event>
}


class ShowcaseEventStreamsApiService(
    private val client: RestClient,
) : ShowcaseEventStreamsApi {
    override fun watchNotifications(
        request: WatchNotificationsOperation.Request,
    ): Flow<StreamMessage<WatchNotificationsOperation.Event>> =
        client
            .eventStream(
                request = request,
                validStatusCodes = setOf(200),
                decodeEvent = WatchNotificationsOperation::decodeEvent,
            )

    override fun generateReport(request: GenerateReportOperation.Request): Flow<GenerateReportOperation.Event> =
        flow {
            val adaptedRequest = request.copy(apiKey = request.apiKey?.takeIf { it.isNotBlank() } ?: client.requireApiKey())
            emitAll(
                client
                    .eventStream(
                        request = adaptedRequest,
                        validStatusCodes = setOf(200),
                        decodeEvent = GenerateReportOperation::decodeEvent,
                    ).map { it.event },
            )
        }
}
