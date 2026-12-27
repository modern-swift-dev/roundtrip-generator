// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.wire.wire.parameters.models

import com.example.api.Identifiable
import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName

// Generated code. Modify at your own risk.
@ObjCName("WireWireParametersChoice")
@Serializable
enum class Choice(
    val rawValue: String,
) : Identifiable<String> {
    @SerialName("a/b\\c")
    Slashed("a/b\\c"),
    ;

    override val id: String
        get() = rawValue
    companion object {
        fun fromValue(value: String): Choice =
            entries.firstOrNull { it.rawValue == value }
                ?: throw IllegalArgumentException("Unknown Choice value: $value")
    }
}
