// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.wire.wire.bodies.models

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
@ObjCName("WireWireBodiesLevel")
@Serializable(with = Level.Serializer::class)
enum class Level(
    val rawValue: Int,
) : Identifiable<Int> {
    Low(1),

    High(2),
    ;

    override val id: Int
        get() = rawValue
    object Serializer : KSerializer<Level> {
        override val descriptor: SerialDescriptor =
            PrimitiveSerialDescriptor("Level", PrimitiveKind.INT)

        override fun deserialize(decoder: Decoder): Level =
            Level.fromValue(decoder.decodeInt())

        override fun serialize(encoder: Encoder, value: Level) {
            encoder.encodeInt(value.rawValue)
        }
    }
    companion object {
        fun fromValue(value: Int): Level =
            entries.firstOrNull { it.rawValue == value }
                ?: throw IllegalArgumentException("Unknown Level value: $value")
    }
}
