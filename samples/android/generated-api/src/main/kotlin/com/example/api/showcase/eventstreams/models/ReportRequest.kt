// Generated code. Do not edit. Generator: KotlinAndroidApiGenerator.
package com.example.api.showcase.eventstreams.models

import com.example.api.StrictIntSerializer
import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable

// Generated code. Modify at your own risk.
@Serializable
data class ReportRequest(
    val query: String,
    @SerialName("row_limit")
    @Serializable(with = StrictIntSerializer::class)
    val rowLimit: Int? = null,
)
