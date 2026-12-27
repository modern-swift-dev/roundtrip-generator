// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.api.showcase.eventstreams.models

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName
import kotlin.time.Instant

// Generated code. Modify at your own risk.
@ObjCName("ShowcaseEventStreamsReportSummary")
@Serializable
@JsonIgnoreUnknownKeys
data class ReportSummary(
    @SerialName("row_count")
    val rowCount: Long,
    @SerialName("completed_at")
    val completedAt: Instant,
)
