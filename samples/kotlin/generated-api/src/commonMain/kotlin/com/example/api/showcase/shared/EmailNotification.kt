// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.api.showcase.shared

import com.example.api.Identifiable
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName

// Generated code. Modify at your own risk.
@ObjCName("ShowcaseEmailNotification")
@Serializable
@JsonIgnoreUnknownKeys
data class EmailNotification(
    override val id: String,
    val subject: String,
    val body: String,
    val recipients: List<String>,
) : Identifiable<String>
