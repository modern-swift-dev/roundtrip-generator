// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.tenant.projecttask.models

import kotlinx.serialization.EncodeDefault
import kotlinx.serialization.ExperimentalSerializationApi
import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlin.time.Instant

// Generated code. Modify at your own risk.
@OptIn(ExperimentalSerializationApi::class)
@Serializable
data class Task(
    val title: String,
    val details: String? = null,
    @SerialName("due_at")
    val dueAt: Instant? = null,
    @EncodeDefault
    val done: Boolean = false,
)
