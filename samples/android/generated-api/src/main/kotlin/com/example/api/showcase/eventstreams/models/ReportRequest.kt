// Generated code. Do not edit. Generator: KotlinAndroidApiGenerator.
package com.example.api.showcase.eventstreams.models

import com.example.api.StrictLongSerializer
import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable

// Generated code. Modify at your own risk.
@Serializable
data class ReportRequest(
    val query: String,
    @SerialName("row_limit")
    @Serializable(with = StrictLongSerializer::class)
    val rowLimit: Long? = null,
)
