// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.location.structure

import com.example.api.PatchableValue
import com.example.api.StructureType
import com.example.api.location.structure.models.PatchedStructure

data class LocationStructurePatchRequest(
    val structureId: Long,
    val body: PatchedStructure,
)
