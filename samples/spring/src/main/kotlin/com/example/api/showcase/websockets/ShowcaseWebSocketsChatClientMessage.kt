// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.showcase.websockets

import com.example.api.GeneratedClientMessageDecoder
import com.example.api.GeneratedWireMessage
import com.example.api.showcase.websockets.models.ChatDraft
import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.Json
import kotlinx.serialization.serializer

@Serializable
sealed interface ShowcaseWebSocketsChatClientMessage {
    @Serializable
    @SerialName("say")
    data class Say(
        val data: ChatDraft,
    ) : ShowcaseWebSocketsChatClientMessage

    @Serializable
    @SerialName("typing")
    data object Typing : ShowcaseWebSocketsChatClientMessage

    companion object : GeneratedClientMessageDecoder<ShowcaseWebSocketsChatClientMessage> {
        override fun fromWireMessage(
            message: GeneratedWireMessage,
            json: Json,
        ): ShowcaseWebSocketsChatClientMessage? =
            when (message.type) {
                "say" -> Say(json.decodeFromJsonElement(serializer<ChatDraft>(), message.requireData()))
                "typing" -> Typing
                else -> null
            }
    }
}
