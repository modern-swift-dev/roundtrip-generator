// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.api.admin.consent.models

import kotlinx.serialization.EncodeDefault
import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName

// Generated code. Modify at your own risk.
@ObjCName("AdminConsentIdentifiedConsent")
@Serializable
@JsonIgnoreUnknownKeys
data class IdentifiedConsent(
    @SerialName("consent_key")
    val consentKey: String,
    val email: String,
    @EncodeDefault(EncodeDefault.Mode.ALWAYS)
    val accepted: Boolean = true,
    @EncodeDefault(EncodeDefault.Mode.NEVER)
    val nickname: String? = null,
    val comment: String? = null,
)
