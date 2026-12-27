// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.api.admin.user.models

import com.example.api.Identifiable
import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName
import kotlin.time.Instant

// Generated code. Modify at your own risk.
@ObjCName("AdminUserIdentifiedUser")
@Serializable
@JsonIgnoreUnknownKeys
data class IdentifiedUser(
    override val id: Long,
    @SerialName("first_name")
    val firstName: String,
    @SerialName("last_name")
    val lastName: String,
    val username: String,
    val email: String? = null,
    val phone: String? = null,
    @SerialName("hire_date")
    val hireDate: Instant? = null,
    @SerialName("birth_date")
    val birthDate: Instant? = null,
    val picture: String? = null,
    @SerialName("creation_date")
    val creationDate: Instant,
    @SerialName("last_update_date")
    val lastUpdateDate: Instant,
) : Identifiable<Long>
