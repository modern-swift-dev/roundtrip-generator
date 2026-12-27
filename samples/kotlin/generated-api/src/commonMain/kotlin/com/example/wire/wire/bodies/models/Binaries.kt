// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.wire.wire.bodies.models

import com.example.api.Base64ByteArray
import com.example.api.LocalizedData
import com.example.api.PatchableValue
import com.example.api.apiContentEquals
import com.example.api.apiContentHashCode
import kotlinx.serialization.EncodeDefault
import kotlinx.serialization.ExperimentalSerializationApi
import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName

// Generated code. Modify at your own risk.
@ObjCName("WireWireBodiesBinaries")
@OptIn(ExperimentalSerializationApi::class)
@Serializable
@JsonIgnoreUnknownKeys
data class Binaries(
    val result: String,
    val other: String,
    val direct: Base64ByteArray,
    val optional: Base64ByteArray? = null,
    val list: List<Base64ByteArray>,
    val map: Map<String, Base64ByteArray>,
    @SerialName("nullable_map")
    val nullableMap: Map<String, Base64ByteArray?>,
    val lists: Map<String, List<Base64ByteArray>>? = null,
    @EncodeDefault(EncodeDefault.Mode.NEVER)
    var patch: PatchableValue<Base64ByteArray> = PatchableValue.Unmodified,
    @SerialName("patch_list")
    @EncodeDefault(EncodeDefault.Mode.NEVER)
    var patchList: PatchableValue<List<Base64ByteArray>> = PatchableValue.Unmodified,
    val localized: LocalizedData<Base64ByteArray>,
) {
    fun resetPatchableFields() {
        patch = PatchableValue.Unmodified
        patchList = PatchableValue.Unmodified
    }
    fun isUnmodified(): Boolean =
        patch == PatchableValue.Unmodified &&
        patchList == PatchableValue.Unmodified
    override fun equals(other: Any?): Boolean {
        if (this === other) return true
        if (other !is Binaries) return false
        if (result != other.result) return false
        if (this.other != other.other) return false
        if (!direct.apiContentEquals(other.direct)) return false
        if (!optional.apiContentEquals(other.optional)) return false
        if (!list.apiContentEquals(other.list)) return false
        if (!map.apiContentEquals(other.map)) return false
        if (!nullableMap.apiContentEquals(other.nullableMap)) return false
        if (!lists.apiContentEquals(other.lists)) return false
        if (!patch.apiContentEquals(other.patch)) return false
        if (!patchList.apiContentEquals(other.patchList)) return false
        if (!localized.apiContentEquals(other.localized)) return false
        return true
    }
    override fun hashCode(): Int {
        var result = this.result.hashCode()
        result = 31 * result + other.hashCode()
        result = 31 * result + direct.apiContentHashCode()
        result = 31 * result + optional.apiContentHashCode()
        result = 31 * result + list.apiContentHashCode()
        result = 31 * result + map.apiContentHashCode()
        result = 31 * result + nullableMap.apiContentHashCode()
        result = 31 * result + lists.apiContentHashCode()
        result = 31 * result + patch.apiContentHashCode()
        result = 31 * result + patchList.apiContentHashCode()
        result = 31 * result + localized.apiContentHashCode()
        return result
    }
}
