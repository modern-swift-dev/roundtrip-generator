// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.wire.wire.bodies

import com.example.wire.LocalizedData
import com.example.wire.apiContentEquals
import com.example.wire.apiContentHashCode

data class WireBodiesBinaryLocalizedRequest(
    val body: LocalizedData<ByteArray>,
) {
    override fun equals(other: Any?): Boolean {
        if (this === other) return true
        if (other !is WireBodiesBinaryLocalizedRequest) return false
        if (!body.apiContentEquals(other.body)) return false
        return true
    }

    override fun hashCode(): Int {
        var result = body.apiContentHashCode()
        return result
    }
}
