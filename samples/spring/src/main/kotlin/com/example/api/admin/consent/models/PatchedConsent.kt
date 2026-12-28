// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.admin.consent.models

import com.example.api.PatchableValue
import kotlinx.serialization.EncodeDefault
import kotlinx.serialization.ExperimentalSerializationApi
import kotlinx.serialization.Serializable

// Generated code. Modify at your own risk.
@OptIn(ExperimentalSerializationApi::class)
@Serializable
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
    init {
        require(accepted != PatchableValue.Modified(null)) { "accepted cannot be null" }
        require(accepted != PatchableValue.Modified(false)) { "accepted must be true" }
        require(nickname != PatchableValue.Modified(null)) { "nickname cannot be null" }
    }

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
