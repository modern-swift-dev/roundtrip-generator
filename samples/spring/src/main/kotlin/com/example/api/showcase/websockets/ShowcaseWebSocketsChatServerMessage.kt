// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.showcase.websockets

import com.example.api.GeneratedServerMessage
import com.example.api.GeneratedWireMessage
import com.example.api.showcase.websockets.models.ChatMember
import com.example.api.showcase.websockets.models.ChatMessage
import com.example.api.showcase.websockets.models.ChatReceipt
import com.example.api.showcase.websockets.models.ChatRejection
import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.Json
import kotlinx.serialization.serializer

@Serializable
sealed interface ShowcaseWebSocketsChatServerMessage : GeneratedServerMessage {
    @Serializable
    @SerialName("accepted")
    data class Accepted(
        val data: ChatReceipt,
    ) : ShowcaseWebSocketsChatServerMessage

    @Serializable
    @SerialName("rejected")
    data class Rejected(
        val data: ChatRejection,
    ) : ShowcaseWebSocketsChatServerMessage

    @Serializable
    @SerialName("message")
    data class Message(
        val data: ChatMessage,
    ) : ShowcaseWebSocketsChatServerMessage

    @Serializable
    @SerialName("member_typing")
    data class MemberTyping(
        val data: ChatMember,
    ) : ShowcaseWebSocketsChatServerMessage

    @Serializable
    @SerialName("room_closing")
    data object RoomClosing : ShowcaseWebSocketsChatServerMessage

    override fun toWireMessage(json: Json): GeneratedWireMessage =
        when (this) {
            is Accepted -> GeneratedWireMessage("accepted", json.encodeToJsonElement(serializer<ChatReceipt>(), data))
            is Rejected -> GeneratedWireMessage("rejected", json.encodeToJsonElement(serializer<ChatRejection>(), data))
            is Message -> GeneratedWireMessage("message", json.encodeToJsonElement(serializer<ChatMessage>(), data))
            is MemberTyping -> GeneratedWireMessage("member_typing", json.encodeToJsonElement(serializer<ChatMember>(), data))
            is RoomClosing -> GeneratedWireMessage("room_closing")
        }
}
