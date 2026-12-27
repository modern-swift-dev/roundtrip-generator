// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.api.tenant.projecttask.models

import com.example.api.Identifiable
import kotlinx.serialization.EncodeDefault
import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName
import kotlin.time.Instant

// Generated code. Modify at your own risk.
@ObjCName("TenantProjectTaskIdentifiedTask")
@Serializable
@JsonIgnoreUnknownKeys
data class IdentifiedTask(
    override val id: String,
    val title: String,
    val details: String? = null,
    @SerialName("due_at")
    val dueAt: Instant? = null,
    @EncodeDefault(EncodeDefault.Mode.ALWAYS)
    val done: Boolean = false,
    @SerialName("creation_date")
    val creationDate: Instant,
    @SerialName("last_update_date")
    val lastUpdateDate: Instant,
) : Identifiable<String>
