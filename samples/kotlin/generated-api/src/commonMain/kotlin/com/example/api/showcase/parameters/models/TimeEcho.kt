// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.api.showcase.parameters.models

import com.example.api.ApiLocalTime
import kotlinx.datetime.LocalDate
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName

// Generated code. Modify at your own risk.
@ObjCName("ShowcaseParametersTimeEcho")
@Serializable
@JsonIgnoreUnknownKeys
data class TimeEcho(
    val days: List<LocalDate>,
    val times: List<ApiLocalTime>,
)
