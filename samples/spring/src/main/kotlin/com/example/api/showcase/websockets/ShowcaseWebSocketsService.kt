// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.showcase.websockets

import com.example.api.GeneratedResponse
import kotlinx.coroutines.flow.Flow
import org.springframework.context.annotation.Fallback
import org.springframework.http.HttpStatus
import org.springframework.stereotype.Service
import org.springframework.web.server.ResponseStatusException

interface ShowcaseWebSocketsService {
    suspend fun chat(
        request: ShowcaseWebSocketsChatRequest,
        incoming: Flow<ShowcaseWebSocketsChatClientMessage>,
    ): Flow<ShowcaseWebSocketsChatServerMessage>
}

@Fallback
@Service
class NotImplementedShowcaseWebSocketsService : ShowcaseWebSocketsService {
    override suspend fun chat(
        request: ShowcaseWebSocketsChatRequest,
        incoming: Flow<ShowcaseWebSocketsChatClientMessage>,
    ): Flow<ShowcaseWebSocketsChatServerMessage> = throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)
}
