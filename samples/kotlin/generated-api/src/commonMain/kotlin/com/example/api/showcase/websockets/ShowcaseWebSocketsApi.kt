// Generated code. Do not edit. Generator: KotlinApiGenerator.
package com.example.api.showcase.websockets

import com.example.api.ApiOperationResult
import com.example.api.ApiResponse
import com.example.api.ApiResponseType
import com.example.api.MessageChannel
import com.example.api.RestClient
import com.rickclephas.kmp.nativecoroutines.NativeCoroutines

interface ShowcaseWebSocketsApi {
    @NativeCoroutines
    suspend fun chat(
        request: ChatOperation.Request,
    ): MessageChannel<ChatOperation.ClientMessage, ChatOperation.ServerMessage>
}


class ShowcaseWebSocketsApiService(
    private val client: RestClient,
) : ShowcaseWebSocketsApi {
    override suspend fun chat(
        request: ChatOperation.Request,
    ): MessageChannel<ChatOperation.ClientMessage, ChatOperation.ServerMessage> {
        val adaptedRequest = request.copy(apiKey = request.apiKey?.takeIf { it.isNotBlank() } ?: client.requireApiKey())
        return client.messageChannel(
            request = adaptedRequest,
            validStatusCodes = setOf(101),
            clientMessageSerializer = ChatOperation.ClientMessage.serializer(),
            serverMessageSerializer = ChatOperation.ServerMessage.serializer(),
        )
    }
}
