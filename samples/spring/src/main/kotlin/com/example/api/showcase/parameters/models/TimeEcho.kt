// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.showcase.parameters.models

import com.example.api.ApiLocalTime
import kotlinx.datetime.LocalDate
import kotlinx.serialization.Serializable

// Generated code. Modify at your own risk.
@Serializable
data class TimeEcho(
    val days: List<LocalDate>,
    val times: List<ApiLocalTime>,
)
