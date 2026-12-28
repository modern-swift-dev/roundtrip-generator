// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.api.showcase.websockets

import com.example.api.GeneratedHandshakeRequest
import com.example.api.GeneratedMessageChannels
import com.example.api.GeneratedResponseEntityEncoder
import com.example.api.GeneratedSecurityMiddleware
import com.example.api.authorize
import jakarta.servlet.http.HttpServletRequest
import kotlinx.coroutines.flow.Flow
import org.springframework.http.MediaType
import org.springframework.http.ResponseEntity
import org.springframework.web.bind.annotation.CookieValue
import org.springframework.web.bind.annotation.DeleteMapping
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.PatchMapping
import org.springframework.web.bind.annotation.PathVariable
import org.springframework.web.bind.annotation.PostMapping
import org.springframework.web.bind.annotation.PutMapping
import org.springframework.web.bind.annotation.RequestBody
import org.springframework.web.bind.annotation.RequestHeader
import org.springframework.web.bind.annotation.RequestParam
import org.springframework.web.bind.annotation.RequestPart
import org.springframework.web.bind.annotation.RestController
import org.springframework.web.socket.config.annotation.WebSocketConfigurer
import org.springframework.web.socket.config.annotation.WebSocketHandlerRegistry

@RestController
class ShowcaseWebSocketsController(
    private val service: ShowcaseWebSocketsService,
    private val security: GeneratedSecurityMiddleware,
    private val messageChannels: GeneratedMessageChannels,
) : WebSocketConfigurer {
    override fun registerWebSocketHandlers(registry: WebSocketHandlerRegistry) {
        messageChannels.register(registry, "/showcase/rooms/{room_id}/chat", ShowcaseWebSocketsChatClientMessage, ::chat)
    }

    private suspend fun chat(
        servletRequest: GeneratedHandshakeRequest,
        incoming: Flow<ShowcaseWebSocketsChatClientMessage>,
    ): Flow<ShowcaseWebSocketsChatServerMessage> {
        this.security.authorize(servletRequest, "Showcase.WebSockets.Chat")
        val serviceRequest =
            ShowcaseWebSocketsChatRequest(
                roomId = servletRequest.pathVariable("room_id"),
                nickname = servletRequest.parameterValues("nickname")?.joinToString(","),
                clientVersion = servletRequest.headerValues("X-Client-Version")?.joinToString(","),
                apiKey =
                    GeneratedHandshakeRequest.required(
                        "Authorization",
                        servletRequest.headerValues("Authorization")?.joinToString(","),
                    ),
            )
        return this.service.chat(serviceRequest, incoming)
    }
}
