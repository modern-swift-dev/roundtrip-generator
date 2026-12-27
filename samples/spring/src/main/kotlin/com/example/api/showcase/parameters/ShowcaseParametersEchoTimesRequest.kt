// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.showcase.parameters

import com.example.api.showcase.parameters.models.TimeEcho
import kotlinx.datetime.LocalTime

data class ShowcaseParametersEchoTimesRequest(
    val pathTime: LocalTime,
    val queryTime: LocalTime,
    val headerTime: LocalTime,
    val cookieTime: LocalTime?,
    val body: TimeEcho,
)
