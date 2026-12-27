// Generated code. Do not edit. Generator: KotlinAndroidApiGenerator.
package com.example.api.showcase.eventstreams.models

import com.example.api.StrictLongSerializer
import kotlinx.serialization.Serializable

// Generated code. Modify at your own risk.
@Serializable
data class ReportRow(
    @Serializable(with = StrictLongSerializer::class)
    val index: Long,
    val value: String,
)
