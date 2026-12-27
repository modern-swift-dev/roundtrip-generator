// Generated code. Do not edit.
@file:OptIn(ExperimentalObjCName::class)

package com.example.wire.wire.bodies.models

import com.example.api.ByteArrayBase64Serializer
import kotlinx.datetime.LocalDate
import kotlinx.datetime.LocalTime
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName
import kotlin.time.Instant

// Generated code. Modify at your own risk.
@ObjCName("WireWireBodiesValues")
@Serializable
@JsonIgnoreUnknownKeys
data class Values(
    val string: String? = null,
    val uuid: String? = null,
    val url: String? = null,
    @Serializable(with = ByteArrayBase64Serializer::class)
    val binary: ByteArray? = null,
    val instant: Instant? = null,
    val day: LocalDate? = null,
    val time: LocalTime? = null,
    val int: Int? = null,
    val double: Double? = null,
    val uint: UInt? = null,
    val uint64: ULong? = null,
    val level: Level? = null,
) {
    override fun equals(other: Any?): Boolean {
        if (this === other) return true
        if (other !is Values) return false
        if (string != other.string) return false
        if (uuid != other.uuid) return false
        if (url != other.url) return false
        val otherByteArray3 = other.binary
        if (binary == null) {
            if (otherByteArray3 != null) return false
        } else if (otherByteArray3 == null || !binary.contentEquals(otherByteArray3)) return false
        if (instant != other.instant) return false
        if (day != other.day) return false
        if (time != other.time) return false
        if (int != other.int) return false
        if (double != other.double) return false
        if (uint != other.uint) return false
        if (uint64 != other.uint64) return false
        if (level != other.level) return false
        return true
    }
    override fun hashCode(): Int {
        var result = (string?.hashCode() ?: 0)
        result = 31 * result + (uuid?.hashCode() ?: 0)
        result = 31 * result + (url?.hashCode() ?: 0)
        result = 31 * result + (binary?.contentHashCode() ?: 0)
        result = 31 * result + (instant?.hashCode() ?: 0)
        result = 31 * result + (day?.hashCode() ?: 0)
        result = 31 * result + (time?.hashCode() ?: 0)
        result = 31 * result + (int?.hashCode() ?: 0)
        result = 31 * result + (double?.hashCode() ?: 0)
        result = 31 * result + (uint?.hashCode() ?: 0)
        result = 31 * result + (uint64?.hashCode() ?: 0)
        result = 31 * result + (level?.hashCode() ?: 0)
        return result
    }
}
