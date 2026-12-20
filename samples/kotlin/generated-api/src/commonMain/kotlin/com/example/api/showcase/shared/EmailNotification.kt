// Generated code. Do not edit.
package com.example.api.showcase.shared

import com.example.api.Identifiable
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys

// Generated code. Modify at your own risk.
@Serializable
@JsonIgnoreUnknownKeys
data class EmailNotification(
    override val id: String,
    val subject: String,
    val body: String,
    val recipients: List<String>,
) : Identifiable<String>
