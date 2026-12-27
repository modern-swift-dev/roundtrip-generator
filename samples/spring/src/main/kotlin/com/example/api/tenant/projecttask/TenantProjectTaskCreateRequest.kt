// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.tenant.projecttask

import com.example.api.tenant.projecttask.models.Task

data class TenantProjectTaskCreateRequest(
    val tenantId: String,
    val projectId: String,
    val body: Task,
)
