// Generated code. Do not edit.
package com.example.api.admin.role.models

import com.example.api.PatchableValue
import kotlinx.serialization.EncodeDefault
import kotlinx.serialization.ExperimentalSerializationApi
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys

// Generated code. Modify at your own risk.
@OptIn(ExperimentalSerializationApi::class)
@Serializable
@JsonIgnoreUnknownKeys
data class PatchedRole(
    @EncodeDefault(EncodeDefault.Mode.NEVER)
    var name: PatchableValue<String> = PatchableValue.Unmodified,
) {
    fun resetPatchableFields() {
        name = PatchableValue.Unmodified
    }
    fun isUnmodified(): Boolean =
        name == PatchableValue.Unmodified
}
