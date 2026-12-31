// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.wire.wire.parameters

data class WireParametersDefaultsRequest(
    val optional: ULong?,
    val optionalList: List<ULong>?,
    val defaulted: UInt = 4000000000u,
    val defaultedList: List<ULong> = listOf(1uL, 18446744073709551615uL),
    val defaultedInt: Long = 5000000000L,
    val defaultedInts: List<Long> = listOf(Long.MIN_VALUE, 9223372036854775807L),
)
