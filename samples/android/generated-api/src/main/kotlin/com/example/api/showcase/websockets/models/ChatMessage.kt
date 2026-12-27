// Generated code. Do not edit. Generator: KotlinAndroidApiGenerator.
package com.example.api.showcase.websockets.models

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlin.time.Instant

// Generated code. Modify at your own risk.
@Serializable
data class ChatMessage(
    @SerialName("message_id")
    val messageId: String,
    val author: String,
    val text: String,
    @SerialName("sent_at")
    val sentAt: Instant,
)
