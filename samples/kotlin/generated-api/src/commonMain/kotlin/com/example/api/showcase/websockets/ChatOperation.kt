// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.api.showcase.websockets

import com.example.api.ApiRequest
import com.example.api.ApiRequestConvertible
import com.example.api.ApiRequestPath
import com.example.api.showcase.websockets.models.ChatDraft
import com.example.api.showcase.websockets.models.ChatMember
import com.example.api.showcase.websockets.models.ChatMessage
import com.example.api.showcase.websockets.models.ChatReceipt
import com.example.api.showcase.websockets.models.ChatRejection
import com.example.api.toApiFormValue
import com.example.api.toApiPathSegment
import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName

@ObjCName("ShowcaseWebSocketsChatOperation")
object ChatOperation {
    data class Request(
        val roomId: String,
        val nickname: String? = null,
        val clientVersion: String? = null,
        val apiKey: String? = null,
    ) : ApiRequestConvertible {
        override fun toApiRequest(): ApiRequest =
            ApiRequest(
                method = "GET",
                path = requestPath(),
                queryParameters = queryParameters(),
                headers = headers(),
                body = null,
                bodyType = null,
                contentType = null,
                accept = "*/*",
            )

        private fun requestPath(): ApiRequestPath {
            val path =
                "/showcase/rooms/{room_id}/chat"
                    .replace("{room_id}", this.roomId.toApiPathSegment())
            return ApiRequestPath.Relative(path = path)
        }

        private fun queryParameters(): Map<String, String> {
            val values = mutableMapOf<String, String>()
            this.nickname?.let { values["nickname"] = it.toApiFormValue() }
            return values
        }

        private fun headers(): Map<String, String> {
            val values = mutableMapOf<String, String>()
            this.clientVersion?.let { values["X-Client-Version"] = it.toApiFormValue() }
            this.apiKey?.takeIf { it.isNotBlank() }?.let { values["Authorization"] = it.toApiFormValue() }
            return values
        }
    }

    @Serializable
    sealed interface ClientMessage {
        @Serializable
        @SerialName("say")
        data class Say(
            val data: ChatDraft,
        ) : ClientMessage

        @Serializable
        @SerialName("typing")
        data object Typing : ClientMessage
    }

    @Serializable
    sealed interface ServerMessage {
        @Serializable
        @SerialName("accepted")
        data class Accepted(
            val data: ChatReceipt,
        ) : ServerMessage

        @Serializable
        @SerialName("rejected")
        data class Rejected(
            val data: ChatRejection,
        ) : ServerMessage

        @Serializable
        @SerialName("message")
        data class Message(
            val data: ChatMessage,
        ) : ServerMessage

        @Serializable
        @SerialName("member_typing")
        data class MemberTyping(
            val data: ChatMember,
        ) : ServerMessage

        @Serializable
        @SerialName("room_closing")
        data object RoomClosing : ServerMessage
    }
}
