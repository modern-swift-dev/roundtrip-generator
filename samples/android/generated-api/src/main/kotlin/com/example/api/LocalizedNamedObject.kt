// Generated code. Do not edit. Generator: KotlinAndroidApiGenerator.
package com.example.api

import com.example.api.StrictLongSerializer
import kotlinx.serialization.Serializable

// Generated code. Modify at your own risk.
@Serializable
data class LocalizedNamedObject(
    @Serializable(with = StrictLongSerializer::class)
    val id: Long,
    val name: LocalizedData<String>,
)
