// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.tenant.project

data class TenantProjectArchiveRequest(
    val tenantId: String,
    val projectId: String,
    val cascade: Boolean = false,
    val idempotencyKey: String,
    val apiKey: String,
)
