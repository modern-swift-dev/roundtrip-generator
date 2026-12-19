// Generated code. Do not edit.
package com.example.api.showcase.eventstreams

import com.example.api.ApiRequest
import com.example.api.ApiRequestConvertible
import com.example.api.ApiRequestPath
import com.example.api.ApiResponseType
import com.example.api.ServerSentEvent
import com.example.api.ServerSentEventDataDecoder
import com.example.api.showcase.eventstreams.models.ReportFailure
import com.example.api.showcase.eventstreams.models.ReportProgress
import com.example.api.showcase.eventstreams.models.ReportRequest
import com.example.api.showcase.eventstreams.models.ReportRow
import com.example.api.showcase.eventstreams.models.ReportSummary
import com.example.api.toApiFormValue
import io.ktor.util.reflect.typeInfo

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
                bodyType = typeInfo<ReportRequest>(),
                contentType = "application/json",
                accept = "text/event-stream",
            )

        private fun requestPath(): ApiRequestPath = ApiRequestPath.Relative(path = "/showcase/events/reports")

        private fun queryParameters(): Map<String, String> = emptyMap()

        private fun headers(): Map<String, String> {
            val values = mutableMapOf<String, String>()
            apiKey?.takeIf { it.isNotBlank() }?.let { values["Authorization"] = it.toApiFormValue() }
            return values
        }
    }

    suspend fun decodeEvent(
        event: ServerSentEvent,
        decoder: ServerSentEventDataDecoder,
    ): GenerateReportEvent? =
        when (event.event) {
            "progress" -> GenerateReportEvent.Progress(decoder.decode(event.data, ApiResponseType<ReportProgress>(typeName = "ReportProgress", mimeType = "application/json")))
            "row_ready" -> GenerateReportEvent.RowReady(decoder.decode(event.data, ApiResponseType<ReportRow>(typeName = "ReportRow", mimeType = "application/json")))
            "completed" -> GenerateReportEvent.Completed(decoder.decode(event.data, ApiResponseType<ReportSummary>(typeName = "ReportSummary", mimeType = "application/json")))
            "failed" -> GenerateReportEvent.Failed(decoder.decode(event.data, ApiResponseType<ReportFailure>(typeName = "ReportFailure", mimeType = "application/json")))
            else -> null
        }
}

sealed interface GenerateReportEvent {
    data class Progress(
        val data: ReportProgress,
    ) : GenerateReportEvent

    data class RowReady(
        val data: ReportRow,
    ) : GenerateReportEvent

    data class Completed(
        val data: ReportSummary,
    ) : GenerateReportEvent

    data class Failed(
        val data: ReportFailure,
    ) : GenerateReportEvent
}
