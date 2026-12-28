// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.api.showcase.eventstreams

import com.example.api.ApiRequest
import com.example.api.ApiRequestConvertible
import com.example.api.ApiRequestPath
import com.example.api.ApiResponseType
import com.example.api.ServerSentEvent
import com.example.api.ServerSentEventDataDecoder
import com.example.api.apiBodySerializer
import com.example.api.showcase.eventstreams.models.ReportFailure
import com.example.api.showcase.eventstreams.models.ReportProgress
import com.example.api.showcase.eventstreams.models.ReportRequest
import com.example.api.showcase.eventstreams.models.ReportRow
import com.example.api.showcase.eventstreams.models.ReportSummary
import com.example.api.toApiFormValue
import com.rickclephas.kmp.nativecoroutines.NativeCoroutinesIgnore
import kotlinx.serialization.serializer
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName

@ObjCName("ShowcaseEventStreamsGenerateReportOperation")
object GenerateReportOperation {
    data class Request(
        val apiKey: String? = null,
        val body: ReportRequest,
    ) : ApiRequestConvertible {
        override fun toApiRequest(): ApiRequest =
            ApiRequest(
                method = "POST",
                path = requestPath(),
                queryParameters = queryParameters(),
                headers = headers(),
                body = body,
                bodyType = apiBodySerializer<ReportRequest>(),
                contentType = "application/json",
                accept = "text/event-stream",
            )

        private fun requestPath(): ApiRequestPath = ApiRequestPath.Relative(path = "/showcase/events/reports")

        private fun queryParameters(): Map<String, String> = emptyMap()

        private fun headers(): Map<String, String> {
            val values = mutableMapOf<String, String>()
            this.apiKey?.takeIf { it.isNotBlank() }?.let { values["Authorization"] = it.toApiFormValue() }
            return values
        }
    }

    sealed interface Event {
        data class Progress(
            val data: ReportProgress,
        ) : Event

        data class RowReady(
            val data: ReportRow,
        ) : Event

        data class Completed(
            val data: ReportSummary,
        ) : Event

        data class Failed(
            val data: ReportFailure,
        ) : Event
    }

    @NativeCoroutinesIgnore
    suspend fun decodeEvent(
        event: ServerSentEvent,
        decoder: ServerSentEventDataDecoder,
    ): Event? =
        when (event.event) {
            "progress" -> Event.Progress(decoder.decode(event.data, ApiResponseType<ReportProgress>(typeName = "ReportProgress", mimeType = "application/json", serializer = serializer())))
            "row_ready" -> Event.RowReady(decoder.decode(event.data, ApiResponseType<ReportRow>(typeName = "ReportRow", mimeType = "application/json", serializer = serializer())))
            "completed" -> Event.Completed(decoder.decode(event.data, ApiResponseType<ReportSummary>(typeName = "ReportSummary", mimeType = "application/json", serializer = serializer())))
            "failed" -> Event.Failed(decoder.decode(event.data, ApiResponseType<ReportFailure>(typeName = "ReportFailure", mimeType = "application/json", serializer = serializer())))
            else -> null
        }
}
