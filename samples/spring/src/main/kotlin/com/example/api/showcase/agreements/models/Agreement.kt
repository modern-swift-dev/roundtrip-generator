// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.showcase.agreements.models

import kotlinx.serialization.EncodeDefault
import kotlinx.serialization.ExperimentalSerializationApi
import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable

// Generated code. Modify at your own risk.
@OptIn(ExperimentalSerializationApi::class)
@Serializable
data class Agreement(
    @SerialName("terms_accepted")
    @EncodeDefault
    val termsAccepted: Boolean = true,
    val withdrawn: Boolean? = null,
    val clause: AgreementClause? = null,
    val clauses: List<AgreementClause>? = null,
    val signature: AgreementSignature? = null,
) {
    init {
        require(termsAccepted != false) { "terms_accepted must be true" }
        require(withdrawn != true) { "withdrawn must be false" }
    }
}
