// Generated code. Do not edit. Generator: KotlinAndroidApiGenerator.
package com.example.wire.wire.streams

import com.example.api.ApiOperationResult
import com.example.api.ApiRequest
import com.example.api.ApiRequestConvertible
import com.example.api.ApiRequestPath
import com.example.api.ApiResponse
import com.example.api.ApiResponseType
import com.example.api.MessageChannel
import com.example.api.RestClient
import com.example.api.StreamMessage
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.emitAll
import kotlinx.coroutines.flow.flow
import kotlinx.coroutines.flow.map

interface WireStreamsApi {
    fun events(

    ): Flow<EventsOperation.Event>

    suspend fun channel(

    ): MessageChannel<ChannelOperation.ClientMessage, ChannelOperation.ServerMessage>
}


class WireStreamsApiService(
    private val client: RestClient,
) : WireStreamsApi {
    override fun events(

    ): Flow<EventsOperation.Event> =
        flow {
            val request = EventsOperation.Request()
            val messages =
                this@WireStreamsApiService.client.stream(
                    request = request,
                    events = EventsOperation.Event.streamEvents,
                    validStatusCodes = setOf(200),
                )
            emitAll(messages.map { it.event })
        }

    override suspend fun channel(

    ): MessageChannel<ChannelOperation.ClientMessage, ChannelOperation.ServerMessage> {
        val request = ChannelOperation.Request()
        return this.client.messageChannel(
            request = request,
            validStatusCodes = setOf(101),
            clientMessageSerializer = ChannelOperation.ClientMessage.serializer(),
            serverMessageSerializer = ChannelOperation.ServerMessage.serializer(),
        )
    }
}
