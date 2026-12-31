// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.wire.wire.bodies.models

import com.example.api.ApiLocalTime
import com.example.api.Base64ByteArray
import com.example.api.apiContentEquals
import com.example.api.apiContentHashCode
import kotlinx.datetime.LocalDate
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
    val binary: Base64ByteArray? = null,
    val instant: Instant? = null,
    val day: LocalDate? = null,
    val time: ApiLocalTime? = null,
    val int: Long? = null,
    val double: Double? = null,
    val uint: ULong? = null,
    val uint64: ULong? = null,
    val level: Level? = null,
) {
    override fun equals(other: Any?): Boolean {
        if (this === other) return true
        if (other !is Values) return false
        if (string != other.string) return false
        if (uuid != other.uuid) return false
        if (url != other.url) return false
        if (!binary.apiContentEquals(other.binary)) return false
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
        result = 31 * result + binary.apiContentHashCode()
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
