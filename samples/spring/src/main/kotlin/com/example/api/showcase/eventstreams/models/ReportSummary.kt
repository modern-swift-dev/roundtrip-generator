// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.showcase.eventstreams.models

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlin.time.Instant

// Generated code. Modify at your own risk.
@Serializable
data class ReportSummary(
    @SerialName("row_count")
    val rowCount: Long,
    @SerialName("completed_at")
    val completedAt: Instant,
)
