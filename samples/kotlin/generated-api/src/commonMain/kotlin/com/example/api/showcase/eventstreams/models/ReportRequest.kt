// Generated code. Do not edit.
package com.example.api.showcase.eventstreams.models

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys

// Generated code. Modify at your own risk.
@Serializable
@JsonIgnoreUnknownKeys
data class ReportRequest(
    val query: String,
    @SerialName("row_limit")
    val rowLimit: Int? = null,
)
