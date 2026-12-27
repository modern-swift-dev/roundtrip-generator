// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.api.showcase.transport.models

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName

// Generated code. Modify at your own risk.
@ObjCName("ShowcaseTransportDeleteReceiptRequest")
@Serializable
@JsonIgnoreUnknownKeys
data class DeleteReceiptRequest(
    @SerialName("upload_ids")
    val uploadIds: List<String>,
    val reason: String? = null,
)
