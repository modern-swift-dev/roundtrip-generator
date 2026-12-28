// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.tenant.project

import com.example.api.tenant.project.models.Project

data class TenantProjectUpdateRequest(
    val tenantId: String,
    val projectId: String,
    val body: Project,
)
