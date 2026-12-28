// Generated code. Do not edit. Generator: KotlinSpringBootGenerator.
package com.example.wire.wire.streams

import com.example.wire.GeneratedEventStreamEncoder
import com.example.wire.GeneratedHandshakeRequest
import com.example.wire.GeneratedMessageChannelRoute
import com.example.wire.GeneratedMessageChannels
import com.example.wire.GeneratedResponseEntityEncoder
import jakarta.servlet.http.HttpServletRequest
import jakarta.servlet.http.HttpServletResponse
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
import org.springframework.web.servlet.mvc.method.annotation.SseEmitter

@RestController
class WireStreamsController(
    private val service: WireStreamsService,
    private val eventStreams: GeneratedEventStreamEncoder,
    private val messageChannels: GeneratedMessageChannels,
) {
    @GetMapping("/wire/streams/events", produces = [MediaType.TEXT_EVENT_STREAM_VALUE])
    suspend fun events(servletRequest: HttpServletRequest): ResponseEntity<SseEmitter> {

        val serviceRequest = WireStreamsEventsRequest()
        val serviceResponse = this.service.events(serviceRequest)
        return this.eventStreams.events(serviceResponse, validStatusCodes = setOf(200))
    }

    @GeneratedMessageChannelRoute("/wire/streams/channel")
    fun channel(
        request: HttpServletRequest,
        response: HttpServletResponse,
    ) {
        messageChannels.serve(request, response, WireStreamsChannelClientMessage, ::channel)
    }

    private suspend fun channel(
        servletRequest: GeneratedHandshakeRequest,
        incoming: Flow<WireStreamsChannelClientMessage>,
    ): Flow<WireStreamsChannelServerMessage> {

        val serviceRequest = WireStreamsChannelRequest()
        return this.service.channel(serviceRequest, incoming)
    }
}
