// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.wire.wire.bodies.models

import com.example.api.PatchableValue
import kotlinx.serialization.EncodeDefault
import kotlinx.serialization.ExperimentalSerializationApi
import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName

// Generated code. Modify at your own risk.
@ObjCName("WireWireBodiesNames")
@OptIn(ExperimentalSerializationApi::class)
@Serializable
@JsonIgnoreUnknownKeys
data class Names(
    @SerialName("created_at")
    val createdAt: String,
    @SerialName("URL")
    val uRL: String,
    val `class`: String,
    @SerialName("owned_by")
    val ownedBy: NameOwner,
    @SerialName("phone_number")
    @EncodeDefault(EncodeDefault.Mode.NEVER)
    var phoneNumber: PatchableValue<String> = PatchableValue.Unmodified,
) {
    // Generated code. Modify at your own risk.
    @Serializable
    @JsonIgnoreUnknownKeys
    data class NameOwner(
        @SerialName("full_name")
        val fullName: String,
    )
    fun resetPatchableFields() {
        phoneNumber = PatchableValue.Unmodified
    }
    fun isUnmodified(): Boolean =
        phoneNumber == PatchableValue.Unmodified
}
