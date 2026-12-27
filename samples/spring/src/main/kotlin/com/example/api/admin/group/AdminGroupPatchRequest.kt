// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.admin.group

import com.example.api.PatchableValue
import com.example.api.admin.group.models.PatchedGroup

data class AdminGroupPatchRequest(
    val groupId: Long,
    val body: PatchedGroup,
)
