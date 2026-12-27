// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.api.showcase.websockets.models

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName
import kotlin.time.Instant

// Generated code. Modify at your own risk.
@ObjCName("ShowcaseWebSocketsChatMessage")
@Serializable
@JsonIgnoreUnknownKeys
data class ChatMessage(
    @SerialName("message_id")
    val messageId: String,
    val author: String,
    val text: String,
    @SerialName("sent_at")
    val sentAt: Instant,
)
