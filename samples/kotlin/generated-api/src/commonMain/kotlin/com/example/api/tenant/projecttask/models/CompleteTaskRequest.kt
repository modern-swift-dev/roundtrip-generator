// Generated code. Do not edit.
package com.example.api.tenant.projecttask.models

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import kotlin.time.Instant

// Generated code. Modify at your own risk.
@Serializable
@JsonIgnoreUnknownKeys
data class CompleteTaskRequest(
    @SerialName("completed_at")
    val completedAt: Instant,
)
