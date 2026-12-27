// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.api.admin.group.models

import com.example.api.PatchableValue
import kotlinx.serialization.EncodeDefault
import kotlinx.serialization.ExperimentalSerializationApi
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName

// Generated code. Modify at your own risk.
@ObjCName("AdminGroupPatchedGroup")
@OptIn(ExperimentalSerializationApi::class)
@Serializable
@JsonIgnoreUnknownKeys
data class PatchedGroup(
    @EncodeDefault(EncodeDefault.Mode.NEVER)
    var name: PatchableValue<String> = PatchableValue.Unmodified,
) {
    fun resetPatchableFields() {
        name = PatchableValue.Unmodified
    }
    fun isUnmodified(): Boolean =
        name == PatchableValue.Unmodified
}
