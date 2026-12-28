// Generated code. Do not edit. Generator: KotlinAndroidApiGenerator.
package com.example.api.showcase.eventstreams

import com.example.api.ApiRequest
import com.example.api.ApiRequestConvertible
import com.example.api.ApiRequestPath
import com.example.api.ApiStreamEventType
import com.example.api.apiBodySerializer
import com.example.api.showcase.eventstreams.models.ReportFailure
import com.example.api.showcase.eventstreams.models.ReportProgress
import com.example.api.showcase.eventstreams.models.ReportRequest
import com.example.api.showcase.eventstreams.models.ReportRow
import com.example.api.showcase.eventstreams.models.ReportSummary
import com.example.api.toApiFormValue
import kotlinx.serialization.serializer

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

        companion object {
            internal val streamEvents: List<ApiStreamEventType<Event>> =
                listOf(
                    ApiStreamEventType.Data("progress", serializer<ReportProgress>()) { Progress(it) },
                    ApiStreamEventType.Data("row_ready", serializer<ReportRow>()) { RowReady(it) },
                    ApiStreamEventType.Data("completed", serializer<ReportSummary>()) { Completed(it) },
                    ApiStreamEventType.Data("failed", serializer<ReportFailure>()) { Failed(it) },
                )
        }
    }
}
