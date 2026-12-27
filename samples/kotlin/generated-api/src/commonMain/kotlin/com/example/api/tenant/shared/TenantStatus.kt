// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.api.tenant.shared

import com.example.api.Identifiable
import kotlinx.serialization.KSerializer
import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.descriptors.PrimitiveKind
import kotlinx.serialization.descriptors.PrimitiveSerialDescriptor
import kotlinx.serialization.descriptors.SerialDescriptor
import kotlinx.serialization.encoding.Decoder
import kotlinx.serialization.encoding.Encoder
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName

// Generated code. Modify at your own risk.
@ObjCName("TenantTenantStatus")
@Serializable(with = TenantStatus.Serializer::class)
enum class TenantStatus(
    val rawValue: String,
) : Identifiable<String> {
    @SerialName("__garbage__")
    Garbage("__garbage__"),

    @SerialName("trial")
    Trial("trial"),

    @SerialName("active")
    Active("active"),

    @SerialName("suspended")
    Suspended("suspended"),
    ;

    object Serializer : KSerializer<TenantStatus> {
        override val descriptor: SerialDescriptor =
            PrimitiveSerialDescriptor("TenantStatus", PrimitiveKind.STRING)

        override fun deserialize(decoder: Decoder): TenantStatus =
            runCatching {
                TenantStatus.fromValue(decoder.decodeString())
            }.getOrElse { Garbage }

        override fun serialize(encoder: Encoder, value: TenantStatus) {
            encoder.encodeString(value.rawValue)
        }
    }
    override val id: String
        get() = rawValue
    companion object {
        fun fromValue(value: String): TenantStatus =
            entries.firstOrNull { it.rawValue == value }
                ?: Garbage
    }
}
