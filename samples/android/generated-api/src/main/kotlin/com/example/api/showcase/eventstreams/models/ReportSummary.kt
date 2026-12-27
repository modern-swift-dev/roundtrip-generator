// Generated code. Do not edit. Generator: KotlinAndroidApiGenerator.
package com.example.api.showcase.eventstreams.models

import com.example.api.StrictLongSerializer
import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlin.time.Instant

// Generated code. Modify at your own risk.
@Serializable
data class ReportSummary(
    @SerialName("row_count")
    @Serializable(with = StrictLongSerializer::class)
    val rowCount: Long,
    @SerialName("completed_at")
    val completedAt: Instant,
)
