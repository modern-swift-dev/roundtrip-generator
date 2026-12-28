// Generated code. Do not edit. Generator: KotlinAndroidApiGenerator.
package com.example.wire.wire.bodies.models

import com.example.api.Identifiable
import com.example.api.StrictIntSerializer
import kotlinx.serialization.Serializable

// Generated code. Modify at your own risk.
@Serializable
data class Label(
    @Serializable(with = StrictIntSerializer::class)
    override val id: Int,
) : Identifiable<Int>
