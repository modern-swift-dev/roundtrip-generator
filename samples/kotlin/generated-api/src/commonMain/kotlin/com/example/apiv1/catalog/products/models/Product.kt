// Generated code. Do not edit.
package com.example.apiv1.catalog.products.models

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys

// Generated code. Modify at your own risk.
@Serializable
@JsonIgnoreUnknownKeys
data class Product(
    val id: String,
    val name: String,
    @SerialName("price_cents")
    val priceCents: Int,
)
