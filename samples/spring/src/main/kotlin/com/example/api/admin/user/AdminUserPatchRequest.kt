// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.admin.user

import com.example.api.PatchableValue
import com.example.api.admin.user.models.PatchedUser

data class AdminUserPatchRequest(
    val userId: Long,
    val body: PatchedUser,
)
