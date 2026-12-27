// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.tenant.projecttask.models

import com.example.api.Identifiable
import kotlinx.serialization.EncodeDefault
import kotlinx.serialization.ExperimentalSerializationApi
import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlin.time.Instant

// Generated code. Modify at your own risk.
@OptIn(ExperimentalSerializationApi::class)
@Serializable
data class IdentifiedTask(
    override val id: String,
    val title: String,
    val details: String? = null,
    @SerialName("due_at")
    val dueAt: Instant? = null,
    @EncodeDefault
    val done: Boolean = false,
    @SerialName("creation_date")
    val creationDate: Instant,
    @SerialName("last_update_date")
    val lastUpdateDate: Instant,
) : Identifiable<String>
