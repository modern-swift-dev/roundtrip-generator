// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.api.showcase.agreements.models

import kotlinx.serialization.EncodeDefault
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName

// Generated code. Modify at your own risk.
@ObjCName("ShowcaseAgreementsAgreementClause")
@Serializable
@JsonIgnoreUnknownKeys
data class AgreementClause(
    @EncodeDefault(EncodeDefault.Mode.ALWAYS)
    val accepted: Boolean = true,
)
