// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.api.location.structure.models

import com.example.api.StructureType
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName

// Generated code. Modify at your own risk.
@ObjCName("LocationStructureStructure")
@Serializable
@JsonIgnoreUnknownKeys
data class Structure(
    val name: String,
    val type: StructureType,
)
