// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.showcase.parameters

import com.example.api.showcase.shared.SampleVisibility

data class ShowcaseParametersEchoValuesRequest(
    val pathNumbers: List<Long>,
    val count: Int,
    val signed: Int?,
    val unsigned: UInt?,
    val wide: ULong?,
    val whole: Long?,
    val flag: Boolean?,
    val visibility: SampleVisibility?,
    val text: String?,
    val filterName: String?,
    val numbers: List<Long>?,
    val unsignedNumbers: List<UInt>?,
    val texts: List<String>?,
    val defaulted: List<String> = listOf("a", "b"),
    val headerNumber: Int?,
    val headerText: String?,
    val headerNumbers: List<Long>?,
    val headerTexts: List<String>?,
    val cookieNumber: Int?,
    val cookieNumbers: List<Long>?,
)
