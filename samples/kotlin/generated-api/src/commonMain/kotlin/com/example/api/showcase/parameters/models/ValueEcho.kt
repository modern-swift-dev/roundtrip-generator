// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.api.showcase.parameters.models

import com.example.api.showcase.shared.SampleVisibility
import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName

// Generated code. Modify at your own risk.
@ObjCName("ShowcaseParametersValueEcho")
@Serializable
@JsonIgnoreUnknownKeys
data class ValueEcho(
    @SerialName("path_numbers")
    val pathNumbers: List<Long>,
    val count: Int,
    val signed: Int? = null,
    val unsigned: UInt? = null,
    val wide: ULong? = null,
    val whole: Long? = null,
    val flag: Boolean? = null,
    val visibility: SampleVisibility? = null,
    val text: String? = null,
    @SerialName("filter_name")
    val filterName: String? = null,
    val numbers: List<Long>? = null,
    @SerialName("unsigned_numbers")
    val unsignedNumbers: List<UInt>? = null,
    val texts: List<String>? = null,
    val defaulted: List<String>? = null,
    @SerialName("header_number")
    val headerNumber: Int? = null,
    @SerialName("header_text")
    val headerText: String? = null,
    @SerialName("header_numbers")
    val headerNumbers: List<Long>? = null,
    @SerialName("header_texts")
    val headerTexts: List<String>? = null,
    @SerialName("cookie_number")
    val cookieNumber: Int? = null,
    @SerialName("cookie_numbers")
    val cookieNumbers: List<Long>? = null,
)
