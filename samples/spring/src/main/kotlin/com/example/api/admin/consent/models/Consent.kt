// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.admin.consent.models

import kotlinx.serialization.EncodeDefault
import kotlinx.serialization.ExperimentalSerializationApi
import kotlinx.serialization.Serializable

// Generated code. Modify at your own risk.
@OptIn(ExperimentalSerializationApi::class)
@Serializable
data class Consent(
    val email: String,
    @EncodeDefault
    val accepted: Boolean = true,
    val nickname: String? = null,
    val comment: String? = null,
) {
    init {
        require(accepted != false) { "accepted must be true" }
    }
}
