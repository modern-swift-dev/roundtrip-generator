// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.api.showcase.shared

import com.example.api.Identifiable
import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName

// Generated code. Modify at your own risk.
@ObjCName("ShowcasePushNotification")
@Serializable
@JsonIgnoreUnknownKeys
data class PushNotification(
    override val id: String,
    val title: String,
    val body: String,
    @SerialName("custom_data")
    val customData: Map<String, String?>,
) : Identifiable<String>
