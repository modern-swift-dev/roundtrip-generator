// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.api.admin.consent.models

import com.example.api.PatchableValue
import kotlinx.serialization.EncodeDefault
import kotlinx.serialization.ExperimentalSerializationApi
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName

// Generated code. Modify at your own risk.
@ObjCName("AdminConsentPatchedConsent")
@OptIn(ExperimentalSerializationApi::class)
@Serializable
@JsonIgnoreUnknownKeys
data class PatchedConsent(
    @EncodeDefault(EncodeDefault.Mode.NEVER)
    var email: PatchableValue<String> = PatchableValue.Unmodified,
    @EncodeDefault(EncodeDefault.Mode.NEVER)
    var accepted: PatchableValue<Boolean> = PatchableValue.Unmodified,
    @EncodeDefault(EncodeDefault.Mode.NEVER)
    var nickname: PatchableValue<String> = PatchableValue.Unmodified,
    @EncodeDefault(EncodeDefault.Mode.NEVER)
    var comment: PatchableValue<String> = PatchableValue.Unmodified,
) {
    fun resetPatchableFields() {
        email = PatchableValue.Unmodified
        accepted = PatchableValue.Unmodified
        nickname = PatchableValue.Unmodified
        comment = PatchableValue.Unmodified
    }
    fun isUnmodified(): Boolean =
        email == PatchableValue.Unmodified &&
        accepted == PatchableValue.Unmodified &&
        nickname == PatchableValue.Unmodified &&
        comment == PatchableValue.Unmodified
}
