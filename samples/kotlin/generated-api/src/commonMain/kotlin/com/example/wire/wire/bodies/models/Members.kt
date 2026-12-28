// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.wire.wire.bodies.models

import com.example.api.Identifiable
import kotlinx.serialization.KSerializer
import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.descriptors.PrimitiveKind
import kotlinx.serialization.descriptors.PrimitiveSerialDescriptor
import kotlinx.serialization.descriptors.SerialDescriptor
import kotlinx.serialization.encoding.Decoder
import kotlinx.serialization.encoding.Encoder
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName

// Generated code. Modify at your own risk.
@ObjCName("WireWireBodiesMembers")
@Serializable
@JsonIgnoreUnknownKeys
data class Members(
    val role: Role,
    val first: Side,
    val second: Side,
) {
    // Generated code. Modify at your own risk.
    @Serializable(with = Role.Serializer::class)
    enum class Role(
        val rawValue: String,
    ) : Identifiable<String> {
        @SerialName("__garbage__")
        Garbage("__garbage__"),

        @SerialName("companion")
        Companion_("companion"),

        @SerialName("serializer")
        Serializer_("serializer"),
        ;

        object Serializer : KSerializer<Role> {
            override val descriptor: SerialDescriptor =
                PrimitiveSerialDescriptor("Role", PrimitiveKind.STRING)

            override fun deserialize(decoder: Decoder): Role =
                runCatching {
                    Role.fromValue(decoder.decodeString())
                }.getOrElse { Garbage }

            override fun serialize(encoder: Encoder, value: Role) {
                encoder.encodeString(value.rawValue)
            }
        }
        override val id: String
            get() = rawValue
        companion object {
            fun fromValue(value: String): Role =
                entries.firstOrNull { it.rawValue == value }
                    ?: Garbage
        }
    }
    // Generated code. Modify at your own risk.
    @Serializable(with = Side.Serializer::class)
    enum class Side(
        val rawValue: Long,
    ) : Identifiable<Long> {
        Minus1(-1L),

        _1(1L),
        ;

        override val id: Long
            get() = rawValue
        object Serializer : KSerializer<Side> {
            override val descriptor: SerialDescriptor =
                PrimitiveSerialDescriptor("Side", PrimitiveKind.LONG)

            override fun deserialize(decoder: Decoder): Side =
                Side.fromValue(decoder.decodeLong())

            override fun serialize(encoder: Encoder, value: Side) {
                encoder.encodeLong(value.rawValue)
            }
        }
        companion object {
            fun fromValue(value: Long): Side =
                entries.firstOrNull { it.rawValue == value }
                    ?: throw IllegalArgumentException("Unknown Side value: $value")
        }
    }
}
