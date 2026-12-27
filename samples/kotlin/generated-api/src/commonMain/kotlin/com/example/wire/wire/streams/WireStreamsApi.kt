// Generated code. Do not edit. Generator: KotlinApiGenerator.
@file:OptIn(ExperimentalObjCName::class)

package com.example.wire.wire.streams

import com.example.api.ApiOperationResult
import com.example.api.ApiResponse
import com.example.api.ApiResponseType
import com.example.api.MessageChannel
import com.example.api.RestClient
import com.rickclephas.kmp.nativecoroutines.NativeCoroutines
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.map
import kotlin.experimental.ExperimentalObjCName
import kotlin.native.ObjCName

@ObjCName("WireWireStreamsApi")
interface WireStreamsApi {
    @NativeCoroutines
    fun events(request: EventsOperation.Request): Flow<EventsOperation.Event>

    @NativeCoroutines
    suspend fun channel(
        request: ChannelOperation.Request,
    ): MessageChannel<ChannelOperation.ClientMessage, ChannelOperation.ServerMessage>
}


@ObjCName("WireWireStreamsApiService")
class WireStreamsApiService(
    private val client: RestClient,
) : WireStreamsApi {
    override fun events(request: EventsOperation.Request): Flow<EventsOperation.Event> =
        client
            .eventStream(
                request = request,
                validStatusCodes = setOf(200),
                decodeEvent = EventsOperation::decodeEvent,
            ).map { it.event }

    override suspend fun channel(
        request: ChannelOperation.Request,
    ): MessageChannel<ChannelOperation.ClientMessage, ChannelOperation.ServerMessage> {
        return client.messageChannel(
            request = request,
            validStatusCodes = setOf(101),
            clientMessageSerializer = ChannelOperation.ClientMessage.serializer(),
            serverMessageSerializer = ChannelOperation.ServerMessage.serializer(),
        )
    }
}
