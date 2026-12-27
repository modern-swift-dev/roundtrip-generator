// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.wire.wire.streams

import com.example.wire.GeneratedResponse
import kotlinx.coroutines.flow.Flow
import org.springframework.context.annotation.Fallback
import org.springframework.http.HttpStatus
import org.springframework.stereotype.Service
import org.springframework.web.server.ResponseStatusException

interface WireStreamsService {
    suspend fun events(request: WireStreamsEventsRequest): GeneratedResponse<Flow<WireStreamsEventsEvent>>

    suspend fun channel(
        request: WireStreamsChannelRequest,
        incoming: Flow<WireStreamsChannelClientMessage>,
    ): Flow<WireStreamsChannelServerMessage>
}

@Fallback
@Service
class NotImplementedWireStreamsService : WireStreamsService {
    override suspend fun events(request: WireStreamsEventsRequest): GeneratedResponse<Flow<WireStreamsEventsEvent>> =
        throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)

    override suspend fun channel(
        request: WireStreamsChannelRequest,
        incoming: Flow<WireStreamsChannelClientMessage>,
    ): Flow<WireStreamsChannelServerMessage> = throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)
}
