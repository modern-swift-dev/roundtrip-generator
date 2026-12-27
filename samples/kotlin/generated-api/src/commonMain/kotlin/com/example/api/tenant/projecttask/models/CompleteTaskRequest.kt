// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.api.tenant.projecttask.models

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName
import kotlin.time.Instant

// Generated code. Modify at your own risk.
@ObjCName("TenantProjectTaskCompleteTaskRequest")
@Serializable
@JsonIgnoreUnknownKeys
data class CompleteTaskRequest(
    @SerialName("completed_at")
    val completedAt: Instant,
)
