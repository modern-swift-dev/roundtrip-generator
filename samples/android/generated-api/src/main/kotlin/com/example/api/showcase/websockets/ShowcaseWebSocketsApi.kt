// Generated code. Do not edit. Generator: KotlinAndroidApiGenerator.
package com.example.api.showcase.websockets

import com.example.api.ApiOperationResult
import com.example.api.ApiRequest
import com.example.api.ApiRequestConvertible
import com.example.api.ApiRequestPath
import com.example.api.ApiResponse
import com.example.api.ApiResponseType
import com.example.api.MessageChannel
import com.example.api.RestClient
import com.example.api.toApiFormValue
import com.example.api.toApiPathSegment

interface ShowcaseWebSocketsApi {
    suspend fun chat(
        roomId: String,
        nickname: String? = null,
        clientVersion: String? = null,
        apiKey: String? = null,
    ): MessageChannel<ChatOperation.ClientMessage, ChatOperation.ServerMessage>
}


class ShowcaseWebSocketsApiService(
    private val client: RestClient,
) : ShowcaseWebSocketsApi {
    override suspend fun chat(
        roomId: String,
        nickname: String?,
        clientVersion: String?,
        apiKey: String?,
    ): MessageChannel<ChatOperation.ClientMessage, ChatOperation.ServerMessage> {
        val request = ChatOperation.Request(roomId = roomId, nickname = nickname, clientVersion = clientVersion, apiKey = apiKey)
        val adaptedRequest = request.copy(apiKey = request.apiKey?.takeIf { it.isNotBlank() } ?: this.client.requireApiKey())
        return this.client.messageChannel(
            request = adaptedRequest,
            validStatusCodes = setOf(101),
            clientMessageSerializer = ChatOperation.ClientMessage.serializer(),
            serverMessageSerializer = ChatOperation.ServerMessage.serializer(),
        )
    }
}
