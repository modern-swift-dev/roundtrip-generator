// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.api.showcase.agreements.models

import kotlinx.serialization.EncodeDefault
import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName

// Generated code. Modify at your own risk.
@ObjCName("ShowcaseAgreementsAgreement")
@Serializable
@JsonIgnoreUnknownKeys
data class Agreement(
    @SerialName("terms_accepted")
    @EncodeDefault(EncodeDefault.Mode.ALWAYS)
    val termsAccepted: Boolean = true,
    val withdrawn: Boolean? = null,
    val clause: AgreementClause? = null,
    val clauses: List<AgreementClause>? = null,
    val signature: AgreementSignature? = null,
)
