// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api

import kotlinx.serialization.KSerializer
import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.descriptors.PrimitiveKind
import kotlinx.serialization.descriptors.PrimitiveSerialDescriptor
import kotlinx.serialization.descriptors.SerialDescriptor
import kotlinx.serialization.encoding.Decoder
import kotlinx.serialization.encoding.Encoder

// Generated code. Modify at your own risk.
@Serializable(with = StructureType.Serializer::class)
enum class StructureType(
    val rawValue: String,
) : Identifiable<String> {
    @SerialName("__garbage__")
    Garbage("__garbage__"),

    @SerialName("plant")
    Plant("plant"),

    @SerialName("production_line")
    ProductionLine("production_line"),

    @SerialName("workstation")
    Workstation("workstation"),

    @SerialName("equipment")
    Equipment("equipment"),
    ;

    object Serializer : KSerializer<StructureType> {
        override val descriptor: SerialDescriptor =
            PrimitiveSerialDescriptor("StructureType", PrimitiveKind.STRING)

        override fun deserialize(decoder: Decoder): StructureType =
            runCatching {
                StructureType.fromValue(decoder.decodeString())
            }.getOrElse { Garbage }

        override fun serialize(
            encoder: Encoder,
            value: StructureType,
        ) {
            encoder.encodeString(value.rawValue)
        }
    }

    override val id: String
        get() = rawValue

    companion object {
        fun fromValue(value: String): StructureType =
            entries.firstOrNull { it.rawValue == value }
                ?: Garbage
    }
}
