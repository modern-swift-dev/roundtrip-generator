// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.wire.wire.bodies.models

import kotlinx.serialization.EncodeDefault
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName

// Generated code. Modify at your own risk.
@ObjCName("WireWireBodiesPresence")
@Serializable
@JsonIgnoreUnknownKeys
data class Presence(
    val name: String,
    @EncodeDefault(EncodeDefault.Mode.NEVER)
    val nick: String? = null,
    val note: String? = null,
)
