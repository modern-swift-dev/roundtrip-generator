// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.api.showcase.websockets.models

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName

// Generated code. Modify at your own risk.
@ObjCName("ShowcaseWebSocketsChatReceipt")
@Serializable
@JsonIgnoreUnknownKeys
data class ChatReceipt(
    @SerialName("request_id")
    val requestId: String,
    @SerialName("message_id")
    val messageId: String,
)
