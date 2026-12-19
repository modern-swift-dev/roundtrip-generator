// Generated code. Do not edit.
package com.example.api.showcase.eventstreams

import com.example.api.showcase.eventstreams.models.ReportFailure
import com.example.api.showcase.eventstreams.models.ReportProgress
import com.example.api.showcase.eventstreams.models.ReportRow
import com.example.api.showcase.eventstreams.models.ReportSummary
import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable

@Serializable
sealed interface ShowcaseEventStreamsGenerateReportEvent {
    @Serializable
    @SerialName("progress")
    data class Progress(
        val data: ReportProgress,
    ) : ShowcaseEventStreamsGenerateReportEvent

    @Serializable
    @SerialName("row_ready")
    data class RowReady(
        val data: ReportRow,
    ) : ShowcaseEventStreamsGenerateReportEvent

    @Serializable
    @SerialName("completed")
    data class Completed(
        val data: ReportSummary,
    ) : ShowcaseEventStreamsGenerateReportEvent

    @Serializable
    @SerialName("failed")
    data class Failed(
        val data: ReportFailure,
    ) : ShowcaseEventStreamsGenerateReportEvent
}
