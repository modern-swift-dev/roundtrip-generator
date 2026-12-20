// Generated code. Do not edit.
package com.example.api.showcase.transport.models

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys

// Generated code. Modify at your own risk.
@Serializable
@JsonIgnoreUnknownKeys
data class DeleteReceiptRequest(
    @SerialName("upload_ids")
    val uploadIds: List<String>,
    val reason: String? = null,
)
