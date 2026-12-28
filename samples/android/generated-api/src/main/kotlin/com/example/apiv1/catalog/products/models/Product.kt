// Generated code. Do not edit. Generator: KotlinAndroidApiGenerator.
package com.example.apiv1.catalog.products.models

import com.example.api.StrictLongSerializer
import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable

// Generated code. Modify at your own risk.
@Serializable
data class Product(
    val id: String,
    val name: String,
    @SerialName("price_cents")
    @Serializable(with = StrictLongSerializer::class)
    val priceCents: Long,
)
