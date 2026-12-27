// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.wire.wire.bodies

import com.example.wire.apiContentEquals
import com.example.wire.apiContentHashCode

data class WireBodiesBinaryListsRequest(
    val body: Map<String, List<ByteArray>>,
) {
    override fun equals(other: Any?): Boolean {
        if (this === other) return true
        if (other !is WireBodiesBinaryListsRequest) return false
        if (!body.apiContentEquals(other.body)) return false
        return true
    }

    override fun hashCode(): Int {
        var result = body.apiContentHashCode()
        return result
    }
}
