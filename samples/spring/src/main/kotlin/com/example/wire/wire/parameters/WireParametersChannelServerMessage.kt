// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.wire.wire.parameters

import com.example.wire.GeneratedServerMessage
import com.example.wire.GeneratedWireMessage
import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.Json
import kotlinx.serialization.serializer

@Serializable
sealed interface WireParametersChannelServerMessage : GeneratedServerMessage {
    @Serializable
    @SerialName("text")
    data class Text(
        val data: String,
    ) : WireParametersChannelServerMessage

    override fun toWireMessage(json: Json): GeneratedWireMessage =
        when (this) {
            is Text -> GeneratedWireMessage("text", json.encodeToJsonElement(serializer<String>(), data))
        }
}
