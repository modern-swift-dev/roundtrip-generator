// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.v1catalog.products.models

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable

// Generated code. Modify at your own risk.
@Serializable
data class Product(
    val id: String,
    val name: String,
    @SerialName("price_cents")
    val priceCents: Long,
)
