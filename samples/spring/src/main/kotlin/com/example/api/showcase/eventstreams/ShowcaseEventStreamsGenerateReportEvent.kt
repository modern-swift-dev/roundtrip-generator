// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.showcase.eventstreams

import com.example.api.GeneratedStreamEvent
import com.example.api.GeneratedWireEvent
import com.example.api.showcase.eventstreams.models.ReportFailure
import com.example.api.showcase.eventstreams.models.ReportProgress
import com.example.api.showcase.eventstreams.models.ReportRow
import com.example.api.showcase.eventstreams.models.ReportSummary
import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.Json
import kotlinx.serialization.serializer

@Serializable
sealed interface ShowcaseEventStreamsGenerateReportEvent : GeneratedStreamEvent {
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

    override fun toWireEvent(json: Json): GeneratedWireEvent =
        when (this) {
            is Progress -> GeneratedWireEvent("progress", json.encodeToJsonElement(serializer<ReportProgress>(), data))
            is RowReady -> GeneratedWireEvent("row_ready", json.encodeToJsonElement(serializer<ReportRow>(), data))
            is Completed -> GeneratedWireEvent("completed", json.encodeToJsonElement(serializer<ReportSummary>(), data))
            is Failed -> GeneratedWireEvent("failed", json.encodeToJsonElement(serializer<ReportFailure>(), data))
        }
}
