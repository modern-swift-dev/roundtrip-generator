// Generated code. Do not edit.
package com.example.wire.wire.bodies

data class WireBodiesBinaryRequest(
    val body: ByteArray,
) {
    override fun equals(other: Any?): Boolean {
        if (this === other) return true
        if (other !is WireBodiesBinaryRequest) return false
        if (!body.contentEquals(other.body)) return false
        return true
    }

    override fun hashCode(): Int {
        var result = body.contentHashCode()
        return result
    }
}
