// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.showcase.websockets.models

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable

// Generated code. Modify at your own risk.
@Serializable
data class ChatRejection(
    @SerialName("request_id")
    val requestId: String,
    val reason: String,
)
