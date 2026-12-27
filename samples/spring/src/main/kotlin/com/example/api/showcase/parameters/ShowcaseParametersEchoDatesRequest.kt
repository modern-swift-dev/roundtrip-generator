// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.showcase.parameters

import kotlinx.datetime.LocalDate
import kotlin.time.Instant

data class ShowcaseParametersEchoDatesRequest(
    val pathDay: LocalDate,
    val pathInstant: Instant,
    val queryDay: LocalDate,
    val queryInstant: Instant?,
    val headerDay: LocalDate?,
    val headerInstant: Instant,
    val cookieDay: LocalDate,
    val cookieInstant: Instant?,
)
