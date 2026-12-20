// Generated code. Do not edit.
package com.example.api.tenant.project.models

import com.example.api.NamedObject
import com.example.api.tenant.shared.TenantStatus
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys

// Generated code. Modify at your own risk.
@Serializable
@JsonIgnoreUnknownKeys
data class Project(
    val name: String,
    val status: TenantStatus,
    val owners: List<NamedObject>,
    val labels: Map<String, String?>,
)
