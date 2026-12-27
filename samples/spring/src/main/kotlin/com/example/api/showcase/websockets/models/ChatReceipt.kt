// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.showcase.websockets.models

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable

// Generated code. Modify at your own risk.
@Serializable
data class ChatReceipt(
    @SerialName("request_id")
    val requestId: String,
    @SerialName("message_id")
    val messageId: String,
)
