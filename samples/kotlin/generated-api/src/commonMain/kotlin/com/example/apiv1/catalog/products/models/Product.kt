// Generated code. Do not edit.
package com.example.apiv1.catalog.products.models

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable

// Generated code. Modify at your own risk.
@Serializable
data class Product(
    val id: String,
    val name: String,
    @SerialName("price_cents")
    val priceCents: Int,
)
