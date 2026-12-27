// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.wire.wire.parameters

import com.example.wire.GeneratedClientMessageDecoder
import com.example.wire.GeneratedWireMessage
import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.Json

@Serializable
sealed interface WireParametersChannelClientMessage {
    @Serializable
    @SerialName("leave")
    data object Leave : WireParametersChannelClientMessage

    companion object : GeneratedClientMessageDecoder<WireParametersChannelClientMessage> {
        override fun fromWireMessage(
            message: GeneratedWireMessage,
            json: Json,
        ): WireParametersChannelClientMessage? =
            when (message.type) {
                "leave" -> Leave
                else -> null
            }
    }
}
