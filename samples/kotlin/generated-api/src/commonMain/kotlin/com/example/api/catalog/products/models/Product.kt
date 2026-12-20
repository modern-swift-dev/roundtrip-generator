// Generated code. Do not edit.
package com.example.api.catalog.products.models

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys

// Generated code. Modify at your own risk.
@Serializable
@JsonIgnoreUnknownKeys
data class Product(
    val id: String,
    val title: String,
    val price: Money,
)
