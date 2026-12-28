// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.apiv1.catalog.products.models

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName

// Generated code. Modify at your own risk.
@ObjCName("V1CatalogProductsProduct")
@Serializable
@JsonIgnoreUnknownKeys
data class Product(
    val id: String,
    val name: String,
    @SerialName("price_cents")
    val priceCents: Long,
)
