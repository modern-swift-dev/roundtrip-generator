// Generated code. Do not edit.
package com.example.api.showcase.websockets

import com.example.api.GeneratedResponse
import kotlinx.coroutines.flow.Flow
import org.springframework.boot.autoconfigure.condition.ConditionalOnMissingBean
import org.springframework.http.HttpStatus
import org.springframework.stereotype.Service
import org.springframework.web.server.ResponseStatusException

interface ShowcaseWebSocketsService {
    suspend fun chat(
        request: ShowcaseWebSocketsChatRequest,
        incoming: Flow<ShowcaseWebSocketsChatClientMessage>,
    ): Flow<ShowcaseWebSocketsChatServerMessage>
}

@ConditionalOnMissingBean(ShowcaseWebSocketsService::class)
@Service
class NotImplementedShowcaseWebSocketsService : ShowcaseWebSocketsService {
    override suspend fun chat(
        request: ShowcaseWebSocketsChatRequest,
        incoming: Flow<ShowcaseWebSocketsChatClientMessage>,
    ): Flow<ShowcaseWebSocketsChatServerMessage> = throw ResponseStatusException(HttpStatus.NOT_IMPLEMENTED)
}
