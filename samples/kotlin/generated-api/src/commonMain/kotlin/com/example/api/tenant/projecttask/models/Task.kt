// Generated code. Do not edit.
package com.example.api.tenant.projecttask.models

import kotlinx.serialization.EncodeDefault
import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import kotlin.time.Instant

// Generated code. Modify at your own risk.
@Serializable
@JsonIgnoreUnknownKeys
data class Task(
    val title: String,
    val details: String? = null,
    @SerialName("due_at")
    val dueAt: Instant? = null,
    @EncodeDefault(EncodeDefault.Mode.ALWAYS)
    val done: Boolean = false,
)
