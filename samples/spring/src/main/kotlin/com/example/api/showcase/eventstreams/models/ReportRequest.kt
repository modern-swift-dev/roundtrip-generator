// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.showcase.eventstreams.models

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable

// Generated code. Modify at your own risk.
@Serializable
data class ReportRequest(
    val query: String,
    @SerialName("row_limit")
    val rowLimit: Long? = null,
)
