// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.showcase.agreements.models

import kotlinx.serialization.EncodeDefault
import kotlinx.serialization.ExperimentalSerializationApi
import kotlinx.serialization.Serializable

// Generated code. Modify at your own risk.
@OptIn(ExperimentalSerializationApi::class)
@Serializable
data class AgreementClause(
    @EncodeDefault
    val accepted: Boolean = true,
) {
    init {
        require(accepted != false) { "accepted must be true" }
    }
}
