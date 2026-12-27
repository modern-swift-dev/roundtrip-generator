// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.api.showcase.eventstreams.models

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName

// Generated code. Modify at your own risk.
@ObjCName("ShowcaseEventStreamsReportFailure")
@Serializable
@JsonIgnoreUnknownKeys
data class ReportFailure(
    val code: String,
    val message: String,
)
