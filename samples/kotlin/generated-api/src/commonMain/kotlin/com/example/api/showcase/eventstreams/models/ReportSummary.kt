// Generated code. Do not edit.
package com.example.api.showcase.eventstreams.models

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import kotlin.time.Instant

// Generated code. Modify at your own risk.
@Serializable
@JsonIgnoreUnknownKeys
data class ReportSummary(
    @SerialName("row_count")
    val rowCount: Long,
    @SerialName("completed_at")
    val completedAt: Instant,
)
