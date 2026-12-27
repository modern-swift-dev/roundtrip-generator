// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.apiv1.catalog.shared

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName

// Generated code. Modify at your own risk.
@ObjCName("V1CatalogProductCategory")
@Serializable
@JsonIgnoreUnknownKeys
data class ProductCategory(
    val id: String,
    val name: String,
)
