// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.api.showcase.samplemodels.models

import com.example.api.Identifiable
import kotlinx.serialization.KSerializer
import kotlinx.serialization.Serializable
import kotlinx.serialization.descriptors.PrimitiveKind
import kotlinx.serialization.descriptors.PrimitiveSerialDescriptor
import kotlinx.serialization.descriptors.SerialDescriptor
import kotlinx.serialization.encoding.Decoder
import kotlinx.serialization.encoding.Encoder
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName

// Generated code. Modify at your own risk.
@ObjCName("ShowcaseSampleModelsSampleScore")
@Serializable(with = SampleScore.Serializer::class)
enum class SampleScore(
    val rawValue: Long,
) : Identifiable<Long> {
    Low(10L),

    Medium(50L),

    High(100L),
    ;

    override val id: Long
        get() = rawValue
    object Serializer : KSerializer<SampleScore> {
        override val descriptor: SerialDescriptor =
            PrimitiveSerialDescriptor("SampleScore", PrimitiveKind.LONG)

        override fun deserialize(decoder: Decoder): SampleScore =
            SampleScore.fromValue(decoder.decodeLong())

        override fun serialize(encoder: Encoder, value: SampleScore) {
            encoder.encodeLong(value.rawValue)
        }
    }
    companion object {
        fun fromValue(value: Long): SampleScore =
            entries.firstOrNull { it.rawValue == value }
                ?: throw IllegalArgumentException("Unknown SampleScore value: $value")
    }
}
