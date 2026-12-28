// Generated code. Do not edit. Generator: KotlinAndroidApiGenerator.
package com.example.api.admin.consent.models

import kotlinx.serialization.EncodeDefault
import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable

// Generated code. Modify at your own risk.
@Serializable
data class IdentifiedConsent(
    @SerialName("consent_key")
    val consentKey: String,
    val email: String,
    @EncodeDefault(EncodeDefault.Mode.ALWAYS)
    val accepted: Boolean = true,
    val nickname: String? = null,
    val comment: String? = null,
)
